# One Touch CC Bot

A Discord bot for the One Touch VR creator programme.

## Features
- `/apply`: private application form (platform, channel, followers, content plan, reason)
- `/status`: applicant checks their latest application
- `/cchelp`: explains the programme
- Staff-only Approve / Reject buttons in the review channel
- Approved applicants receive the configured One Touch CC role
- SQLite application records and optional decision log

Applications are always reviewed by authorised staff. The bot never auto-approves applicants.

## Required Discord setup
1. Create an application in the Discord Developer Portal and add a Bot user.
2. Enable the **Server Members Intent** for role assignment.
3. Invite the bot to your One Touch VR server with these scopes: `bot`, `applications.commands`.
4. Give it only the permissions it needs: View Channels, Send Messages, Embed Links, Read Message History, Use Application Commands, and Manage Roles.
5. Move the bot's role above the `One Touch CC` role in Server Settings → Roles.
6. Create a private staff review channel and a private staff role. Create the `One Touch CC` role.
7. Copy the IDs for the server, bot application, application channel, staff role(s), and CC role. Enable Developer Mode in Discord to copy IDs.

## Environment variables
Copy `.env.example` to `.env` locally or enter the values as private environment variables on your host:
- `DISCORD_TOKEN`: bot token (secret; never share or commit it)
- `DISCORD_CLIENT_ID`: application ID
- `DISCORD_GUILD_ID`: One Touch VR server ID
- `STAFF_ROLE_IDS`: comma-separated staff role IDs
- `CC_ROLE_ID`: role ID granted on approval
- `APPLICATION_CHANNEL_ID`: private staff review channel ID
- `LOG_CHANNEL_ID`: optional staff log channel ID
- `DB_PATH`: optional path to persistent SQLite database file

Never paste a bot token into chat, screenshots, GitHub files, or public channels. If it is exposed, reset it immediately in the Developer Portal.

## Run
Requires Node.js 20+:
```bash
npm install
npm run register
npm start
```

Keep the process running on a host that supports persistent background Node.js services and persistent disk storage. Do not use a temporary filesystem for the SQLite database, or applications may be lost on restart.

## Important
- This folder is separate from the One Touch VR game code.
- The bot source is prepared, but it is not online until a Discord application is created, environment variables are configured, commands are registered, and the process is deployed.
- Review applicant content respectfully. Follower counts are self-reported and should not be the only acceptance criterion.