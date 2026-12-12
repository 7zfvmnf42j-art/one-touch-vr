require("dotenv").config();
const Database = require("better-sqlite3");
const {
  Client, GatewayIntentBits, Events, ModalBuilder, TextInputBuilder,
  TextInputStyle, ActionRowBuilder, EmbedBuilder, ButtonBuilder,
  ButtonStyle, MessageFlags
} = require("discord.js");

const required = [
  "DISCORD_TOKEN", "APPLICATION_CHANNEL_ID", "CC_ROLE_ID", "STAFF_ROLE_IDS"
];
for (const key of required) {
  if (!process.env[key]) throw new Error(`Missing environment variable: ${key}`);
}

const staffRoleIds = new Set(process.env.STAFF_ROLE_IDS.split(",").map(x => x.trim()).filter(Boolean));
const db = new Database(process.env.DB_PATH || "one-touch-cc.sqlite");
db.pragma("journal_mode = WAL");
db.exec(`
  CREATE TABLE IF NOT EXISTS applications (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    username TEXT NOT NULL,
    platform TEXT NOT NULL,
    channel_name TEXT NOT NULL,
    followers TEXT NOT NULL,
    content TEXT NOT NULL,
    reason TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',
    reviewer_id TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
  );
`);
const insertApplication = db.prepare(`
  INSERT INTO applications (user_id, username, platform, channel_name, followers, content, reason)
  VALUES (?, ?, ?, ?, ?, ?, ?)
`);
const latestForUser = db.prepare("SELECT * FROM applications WHERE user_id = ? ORDER BY id DESC LIMIT 1");
const findById = db.prepare("SELECT * FROM applications WHERE id = ?");
const setDecision = db.prepare("UPDATE applications SET status = ?, reviewer_id = ? WHERE id = ? AND status = 'pending'");

const client = new Client({ intents: [GatewayIntentBits.Guilds, GatewayIntentBits.GuildMembers] });

function isStaff(interaction) {
  return interaction.member?.roles?.cache?.some(role => staffRoleIds.has(role.id)) ?? false;
}
function reviewButtons(id) {
  return new ActionRowBuilder().addComponents(
    new ButtonBuilder().setCustomId(`cc:approve:${id}`).setLabel("Approve").setStyle(ButtonStyle.Success),
    new ButtonBuilder().setCustomId(`cc:reject:${id}`).setLabel("Reject").setStyle(ButtonStyle.Danger)
  );
}
function applicationEmbed(app) {
  return new EmbedBuilder()
    .setColor(0x28c76f)
    .setTitle(`One Touch CC Application #${app.id}`)
    .setDescription(`Applicant: <@${app.user_id}> (\`${app.username}\`)`)
    .addFields(
      { name: "Platform", value: app.platform, inline: true },
      { name: "Channel", value: app.channel_name, inline: true },
      { name: "Followers", value: app.followers, inline: true },
      { name: "Content plan", value: app.content },
      { name: "Why One Touch?", value: app.reason },
      { name: "Status", value: app.status.toUpperCase(), inline: true }
    )
    .setFooter({ text: "One Touch VR • Creator Programme" })
    .setTimestamp(new Date());
}

client.once(Events.ClientReady, readyClient => {
  console.log(`One Touch CC Bot online as ${readyClient.user.tag}`);
});

client.on(Events.InteractionCreate, async interaction => {
  try {
    if (interaction.isChatInputCommand()) {
      if (interaction.commandName === "cchelp") {
        return interaction.reply({
          content: "**One Touch Creator Programme**\nUse /apply to send an application and /status to check it. Every application is reviewed by the team. Approval is not guaranteed.",
          flags: MessageFlags.Ephemeral
        });
      }

      if (interaction.commandName === "apply") {
        const modal = new ModalBuilder()
          .setCustomId("cc:application")
          .setTitle("One Touch CC Application");
        const fields = [
          ["platform", "TikTok, YouTube or both", "Short answer", TextInputStyle.Short],
          ["channel", "Your channel username or link", "Do not include passwords", TextInputStyle.Short],
          ["followers", "How many followers do you have?", "Approximate number is fine", TextInputStyle.Short],
          ["content", "What One Touch content will you make?", "Clips, tutorials, reviews...", TextInputStyle.Paragraph],
          ["reason", "Why should we consider you?", "A few sentences", TextInputStyle.Paragraph]
        ];
        for (const [id, label, placeholder, style] of fields) {
          const input = new TextInputBuilder().setCustomId(id).setLabel(label).setPlaceholder(placeholder).setStyle(style).setRequired(true).setMaxLength(style === TextInputStyle.Paragraph ? 800 : 120);
          modal.addComponents(new ActionRowBuilder().addComponents(input));
        }
        return interaction.showModal(modal);
      }

      if (interaction.commandName === "status") {
        const app = latestForUser.get(interaction.user.id);
        return interaction.reply({
          content: app ? `Your latest application is **#${app.id}** — **${app.status.toUpperCase()}**.\nSubmitted: ${app.created_at} UTC.` : "You haven't applied yet. Use /apply to get started.",
          flags: MessageFlags.Ephemeral
        });
      }
    }

    if (interaction.isModalSubmit() && interaction.customId === "cc:application") {
      await interaction.deferReply({ flags: MessageFlags.Ephemeral });
      const app = {
        user_id: interaction.user.id,
        username: interaction.user.tag,
        platform: interaction.fields.getTextInputValue("platform"),
        channel_name: interaction.fields.getTextInputValue("channel"),
        followers: interaction.fields.getTextInputValue("followers"),
        content: interaction.fields.getTextInputValue("content"),
        reason: interaction.fields.getTextInputValue("reason")
      };
      const result = insertApplication.run(app.user_id, app.username, app.platform, app.channel_name, app.followers, app.content, app.reason);
      app.id = Number(result.lastInsertRowid);
      app.status = "pending";
      const channel = await client.channels.fetch(process.env.APPLICATION_CHANNEL_ID);
      if (!channel?.isTextBased()) throw new Error("Application channel is missing or is not a text channel.");
      await channel.send({ embeds: [applicationEmbed(app)], components: [reviewButtons(app.id)] });
      return interaction.editReply("Your application has been submitted for staff review. Use /status to check it.");
    }

    if (interaction.isButton() && interaction.customId.startsWith("cc:")) {
      if (!isStaff(interaction)) {
        return interaction.reply({ content: "Only authorised One Touch staff can review applications.", flags: MessageFlags.Ephemeral });
      }
      const [, decision, rawId] = interaction.customId.split(":");
      const id = Number(rawId);
      const app = findById.get(id);
      if (!app) return interaction.reply({ content: "Application not found.", flags: MessageFlags.Ephemeral });
      if (app.status !== "pending") return interaction.reply({ content: `This application was already ${app.status}.`, flags: MessageFlags.Ephemeral });
      const nextStatus = decision === "approve" ? "approved" : "rejected";
      const changed = setDecision.run(nextStatus, interaction.user.id, id);
      if (!changed.changes) return interaction.reply({ content: "This application has already been reviewed.", flags: MessageFlags.Ephemeral });

      if (nextStatus === "approved") {
        const guild = interaction.guild;
        const member = await guild.members.fetch(app.user_id);
        await member.roles.add(process.env.CC_ROLE_ID, "One Touch CC application approved");
      }
      const updated = findById.get(id);
      await interaction.update({ embeds: [applicationEmbed(updated).setColor(nextStatus === "approved" ? 0x28c76f : 0xe74c3c)], components: [] });
      const applicant = await client.users.fetch(app.user_id);
      await applicant.send(nextStatus === "approved"
        ? "Congratulations! Your One Touch VR CC application has been approved. Your creator role has been added."
        : "Thanks for applying to the One Touch VR creator programme. Your application was not approved this time.");
      if (process.env.LOG_CHANNEL_ID) {
        const log = await client.channels.fetch(process.env.LOG_CHANNEL_ID);
        if (log?.isTextBased()) await log.send(`CC application #${id} **${nextStatus}** by <@${interaction.user.id}>.`);
      }
    }
  } catch (error) {
    console.error(error);
    const message = "Something went wrong. Please tell a One Touch administrator.";
    if (interaction.deferred || interaction.replied) {
      await interaction.followUp({ content: message, flags: MessageFlags.Ephemeral }).catch(() => {});
    } else {
      await interaction.reply({ content: message, flags: MessageFlags.Ephemeral }).catch(() => {});
    }
  }
});

client.login(process.env.DISCORD_TOKEN);