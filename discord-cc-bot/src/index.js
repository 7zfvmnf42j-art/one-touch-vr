require("dotenv").config();
const Database = require("better-sqlite3");
const {
  Client, GatewayIntentBits, Events, ModalBuilder, TextInputBuilder,
  TextInputStyle, ActionRowBuilder, EmbedBuilder, ButtonBuilder,
  ButtonStyle, MessageFlags
} = require("discord.js");

const required = ["DISCORD_TOKEN", "APPLICATION_CHANNEL_ID", "CC_ROLE_ID", "STAFF_ROLE_IDS"];
for (const key of required) {
  if (!process.env[key]) throw new Error(\`Missing environment variable: \${key}\`);
}

const staffRoleIds = new Set(process.env.STAFF_ROLE_IDS.split(",").map(v => v.trim()).filter(Boolean));
const BADGE_TIERS = [
  { key: "BRONZE", name: "Bronze CC", views: 2500, colour: 0xcd7f32 },
  { key: "SILVER", name: "Silver CC", views: 5000, colour: 0xc0c0c0 },
  { key: "PLATINUM", name: "Platinum CC", views: 10000, colour: 0x8dd8d0 },
  { key: "DIAMOND", name: "Diamond CC", views: 20000, colour: 0x55c8ed },
  { key: "SAPPHIRE", name: "Sapphire CC", views: 35000, colour: 0x1769d2 },
  { key: "EMERALD", name: "Emerald CC", views: 50000, colour: 0x20a36b }
];

function parseCount(value, label) {
  const normalised = String(value).replace(/[,\s]/g, "");
  if (!/^\d+$/.test(normalised)) throw new Error(\`\${label} must be a whole number, e.g. 2500.\`);
  const count = Number(normalised);
  if (!Number.isSafeInteger(count) || count < 0) throw new Error(\`\${label} is outside the supported range.\`);
  return count;
}
function formatCount(value) { return Number(value || 0).toLocaleString("en-GB"); }
function getEligibleTier(views) {
  return [...BADGE_TIERS].reverse().find(tier => views >= tier.views) || null;
}
function getBadgeRoleIds() {
  const roles = new Map();
  for (const entry of (process.env.CC_BADGE_ROLE_IDS || "").split(",")) {
    const [key, roleId] = entry.split(":").map(v => v?.trim());
    if (key && roleId) roles.set(key.toUpperCase(), roleId);
  }
  return roles;
}
const badgeRoleIds = getBadgeRoleIds();

const db = new Database(process.env.DB_PATH || "one-touch-cc.sqlite");
db.pragma("journal_mode = WAL");
db.exec(\`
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
\`);

// Add the new CC fields to existing databases while preserving previous applications.
const columns = new Set(db.pragma("table_info(applications)").map(column => column.name));
if (!columns.has("followers_count")) db.exec("ALTER TABLE applications ADD COLUMN followers_count INTEGER NOT NULL DEFAULT 0");
if (!columns.has("lifetime_views")) db.exec("ALTER TABLE applications ADD COLUMN lifetime_views INTEGER NOT NULL DEFAULT 0");
if (!columns.has("evidence_links")) db.exec("ALTER TABLE applications ADD COLUMN evidence_links TEXT NOT NULL DEFAULT ''");
if (!columns.has("eligible_badge")) db.exec("ALTER TABLE applications ADD COLUMN eligible_badge TEXT NOT NULL DEFAULT 'No tier yet'");

const insertApplication = db.prepare(\`
  INSERT INTO applications
    (user_id, username, platform, channel_name, followers, content, reason,
     followers_count, lifetime_views, evidence_links, eligible_badge)
  VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
\`);
const latestForUser = db.prepare("SELECT * FROM applications WHERE user_id = ? ORDER BY id DESC LIMIT 1");
const findById = db.prepare("SELECT * FROM applications WHERE id = ?");
const setDecision = db.prepare("UPDATE applications SET status = ?, reviewer_id = ? WHERE id = ? AND status = 'pending'");

const client = new Client({ intents: [GatewayIntentBits.Guilds, GatewayIntentBits.GuildMembers] });

async function isStaff(interaction) {
  if (!interaction.inGuild()) return false;
  const member = await interaction.guild.members.fetch(interaction.user.id);
  return member.roles.cache.some(role => staffRoleIds.has(role.id));
}
function reviewButtons(id) {
  return new ActionRowBuilder().addComponents(
    new ButtonBuilder().setCustomId(\`cc:approve:\${id}\`).setLabel("Approve").setStyle(ButtonStyle.Success),
    new ButtonBuilder().setCustomId(\`cc:reject:\${id}\`).setLabel("Reject").setStyle(ButtonStyle.Danger)
  );
}
function applicationEmbed(app) {
  const tier = BADGE_TIERS.find(item => item.key === app.eligible_badge);
  return new EmbedBuilder()
    .setColor(tier?.colour || 0x52657a)
    .setTitle(\`One Touch CC Application #\${app.id}\`)
    .setDescription(\`Applicant: <@\${app.user_id}> (\${app.username})\`)
    .addFields(
      { name: "Platform", value: app.platform || "Not supplied", inline: true },
      { name: "Channel", value: app.channel_name || "Not supplied", inline: true },
      { name: "Followers", value: formatCount(app.followers_count), inline: true },
      { name: "All-time views", value: formatCount(app.lifetime_views), inline: true },
      { name: "View-based badge level", value: tier?.name || "No tier yet", inline: true },
      { name: "Verified Creator eligibility", value: app.followers_count >= 1000 ? "Meets 1,000-follower requirement (staff approval still needed)" : "Below 1,000 followers", inline: true },
      { name: "Status", value: String(app.status).toUpperCase(), inline: true },
      { name: "Content plan", value: (app.content || "Not supplied").slice(0, 1024) },
      { name: "Video links", value: (app.evidence_links || "Not supplied").slice(0, 1024) }
    )
    .setFooter({ text: "One Touch VR • CC applications reviewed by staff" })
    .setTimestamp(new Date(app.created_at || Date.now()));
}
function badgeList() {
  return BADGE_TIERS.map(t => \`**\${t.name}** — \${formatCount(t.views)} total views\`).join("\\n");
}

client.once(Events.ClientReady, readyClient => {
  console.log(\`One Touch CC Bot online as \${readyClient.user.tag}\`);
  console.log("CC badge thresholds loaded: lifetime views, not averages.");
});

client.on(Events.InteractionCreate, async interaction => {
  try {
    if (interaction.isChatInputCommand()) {
      if (interaction.commandName === "cchelp") {
        return interaction.reply({
          content: "**One Touch Creator Programme**\\nUse /apply to apply and /status to check your application. CC levels use total lifetime views across all your videos, not an average. Every application is reviewed by staff.",
          flags: MessageFlags.Ephemeral
        });
      }
      if (interaction.commandName === "badges") {
        return interaction.reply({
          content: "**One Touch CC badge requirements**\\n" + badgeList() +
            "\\n\\n**Verified Creator** — 1,000 followers and staff approval.\\nViews are combined all-time views across your videos.",
          flags: MessageFlags.Ephemeral
        });
      }
      if (interaction.commandName === "apply") {
        const modal = new ModalBuilder().setCustomId("cc:application").setTitle("One Touch CC Application");
        const fields = [
          ["platform", "Platform (TikTok / YouTube / both)", "Where you post One Touch content", TextInputStyle.Short, 80],
          ["channel", "Channel name or profile link", "Your public creator profile", TextInputStyle.Short, 120],
          ["followers", "Current follower count", "Enter a number, e.g. 1200", TextInputStyle.Short, 20],
          ["lifetime_views", "Total all-time video views", "Combined views across all your videos", TextInputStyle.Short, 20],
          ["content_evidence", "Content plan and video links", "Tell us what you make and add links to your videos", TextInputStyle.Paragraph, 1000]
        ];
        for (const [id, label, placeholder, style, maxLength] of fields) {
          const input = new TextInputBuilder().setCustomId(id).setLabel(label)
            .setPlaceholder(placeholder).setStyle(style).setRequired(true).setMaxLength(maxLength);
          modal.addComponents(new ActionRowBuilder().addComponents(input));
        }
        return interaction.showModal(modal);
      }
      if (interaction.commandName === "status") {
        const app = latestForUser.get(interaction.user.id);
        return interaction.reply({
          content: app
            ? \`Your latest application is #\${app.id} — \${app.status.toUpperCase()}.\\nAll-time views submitted: \${formatCount(app.lifetime_views)}.\\nView-based level: \${app.eligible_badge}.\\nSubmitted: \${app.created_at} UTC.\`
            : "You haven't applied yet. Use /apply to get started.",
          flags: MessageFlags.Ephemeral
        });
      }
    }

    if (interaction.isModalSubmit() && interaction.customId === "cc:application") {
      await interaction.deferReply({ flags: MessageFlags.Ephemeral });
      let followersCount;
      let lifetimeViews;
      try {
        followersCount = parseCount(interaction.fields.getTextInputValue("followers"), "Follower count");
        lifetimeViews = parseCount(interaction.fields.getTextInputValue("lifetime_views"), "All-time views");
      } catch (error) {
        return interaction.editReply(error.message);
      }

      const submittedText = interaction.fields.getTextInputValue("content_evidence").trim();
      const evidenceLinks = (submittedText.match(/https?:\/\/\S+/g) || []).join("\\n");
      if (!evidenceLinks) return interaction.editReply("Please include at least one public link to a video so staff can check your content and view total.");
      const contentPlan = submittedText.replace(/https?:\/\/\S+/g, "").trim() || "See submitted video links.";
      const tier = getEligibleTier(lifetimeViews);
      const app = {
        user_id: interaction.user.id,
        username: interaction.user.tag,
        platform: interaction.fields.getTextInputValue("platform").trim(),
        channel_name: interaction.fields.getTextInputValue("channel").trim(),
        followers: String(followersCount),
        followers_count: followersCount,
        lifetime_views: lifetimeViews,
        content: contentPlan,
        evidence_links: evidenceLinks,
        reason: "Submitted through the One Touch CC application form.",
        eligible_badge: tier?.key || "No tier yet",
        status: "pending"
      };

      const result = insertApplication.run(
        app.user_id, app.username, app.platform, app.channel_name, app.followers,
        app.content, app.reason, app.followers_count, app.lifetime_views,
        app.evidence_links, app.eligible_badge
      );
      app.id = Number(result.lastInsertRowid);
      app.created_at = new Date().toISOString();

      const channel = await client.channels.fetch(process.env.APPLICATION_CHANNEL_ID);
      if (!channel?.isTextBased()) throw new Error("Application channel is missing or is not a text channel.");
      await channel.send({
        embeds: [applicationEmbed(app)],
        components: [reviewButtons(app.id)],
        allowedMentions: { users: [app.user_id] }
      });

      return interaction.editReply(
        \`Application sent to staff. You submitted \${formatCount(lifetimeViews)} all-time views. \` +
        \`Your view-based level is \${tier?.name || "below Bronze"}. Staff will check your application before deciding. Use /status to check it.\`
      );
    }

    if (interaction.isButton() && interaction.customId.startsWith("cc:")) {
      if (!await isStaff(interaction)) {
        return interaction.reply({ content: "Only authorised One Touch staff can review applications.", flags: MessageFlags.Ephemeral });
      }
      const [, decision, rawId] = interaction.customId.split(":");
      if (!["approve", "reject"].includes(decision)) {
        return interaction.reply({ content: "Unknown review action.", flags: MessageFlags.Ephemeral });
      }
      const id = Number(rawId);
      if (!Number.isSafeInteger(id) || id < 1) {
        return interaction.reply({ content: "Invalid application number.", flags: MessageFlags.Ephemeral });
      }
      const app = findById.get(id);
      if (!app) return interaction.reply({ content: "Application not found.", flags: MessageFlags.Ephemeral });
      if (app.status !== "pending") {
        return interaction.reply({ content: \`This application was already \${app.status}.\`, flags: MessageFlags.Ephemeral });
      }

      const nextStatus = decision === "approve" ? "approved" : "rejected";
      if (nextStatus === "approved") {
        // Keep the application pending if Discord cannot assign the roles.
        const member = await interaction.guild.members.fetch(app.user_id);
        await member.roles.add(process.env.CC_ROLE_ID, \`One Touch CC application #\${id} approved\`);
        const tier = BADGE_TIERS.find(item => item.key === app.eligible_badge);
        const tierRoleId = tier ? badgeRoleIds.get(tier.key) : null;
        if (tierRoleId) await member.roles.add(tierRoleId, \`One Touch \${tier.name} awarded\`);
        if (app.followers_count >= 1000 && process.env.VERIFIED_CREATOR_ROLE_ID) {
          await member.roles.add(process.env.VERIFIED_CREATOR_ROLE_ID, "One Touch Verified Creator approved");
        }
      }

      const changed = setDecision.run(nextStatus, interaction.user.id, id);
      if (!changed.changes) {
        return interaction.reply({ content: "Another staff member has already reviewed this application.", flags: MessageFlags.Ephemeral });
      }
      const updated = findById.get(id);
      await interaction.update({
        embeds: [applicationEmbed(updated).setColor(nextStatus === "approved" ? 0x28c76f : 0xe74c3c)],
        components: []
      });

      const applicant = await client.users.fetch(app.user_id).catch(() => null);
      if (applicant) {
        const message = nextStatus === "approved"
          ? \`Your One Touch VR CC application has been approved. Your CC role has been added. View-based level: \${app.eligible_badge}. Thanks for making content for One Touch!\`
          : "Thanks for applying to the One Touch VR creator programme. Your application was not approved this time.";
        await applicant.send(message).catch(() => null);
      }
      if (process.env.LOG_CHANNEL_ID) {
        const log = await client.channels.fetch(process.env.LOG_CHANNEL_ID).catch(() => null);
        if (log?.isTextBased()) {
          await log.send(\`CC application #\${id} \${nextStatus} by <@\${interaction.user.id}>.\`,
            { allowedMentions: { users: [interaction.user.id] } }).catch(() => null);
        }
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
