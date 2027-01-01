require("dotenv").config();
const { REST, Routes, SlashCommandBuilder } = require("discord.js");

const required = ["DISCORD_TOKEN", "DISCORD_CLIENT_ID", "DISCORD_GUILD_ID"];
for (const key of required) {
  if (!process.env[key]) throw new Error(\`Missing environment variable: \${key}\`);
}

const commands = [
  new SlashCommandBuilder().setName("apply").setDescription("Apply to become an official One Touch VR creator"),
  new SlashCommandBuilder().setName("status").setDescription("Check the status of your latest CC application"),
  new SlashCommandBuilder().setName("cchelp").setDescription("See how the One Touch creator programme works"),
  new SlashCommandBuilder().setName("badges").setDescription("See the One Touch CC badge view requirements")
].map(command => command.toJSON());

const rest = new REST({ version: "10" }).setToken(process.env.DISCORD_TOKEN);
rest.put(Routes.applicationGuildCommands(process.env.DISCORD_CLIENT_ID, process.env.DISCORD_GUILD_ID), { body: commands })
  .then(() => console.log("Registered One Touch CC commands."))
  .catch(error => { console.error("Command registration failed:", error); process.exitCode = 1; });
