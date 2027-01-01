# One Touch CC Bot

Discord bot for One Touch VR's Content Creator programme.

## Commands
- /apply — submit a private application.
- /status — check the latest application and submitted view count.
- /badges — show CC badge requirements.
- /cchelp — explain the creator programme.

## CC badge requirements
Views mean **total lifetime views across all videos combined**. They are not an average and are not limited to a recent period.

| Badge | All-time views |
|---|---:|
| Bronze CC | 2,500 |
| Silver CC | 5,000 |
| Platinum CC | 10,000 |
| Diamond CC | 20,000 |
| Sapphire CC | 35,000 |
| Emerald CC | 50,000 |

Verified Creator requires at least 1,000 followers and staff approval.

The bot displays the view-based level matching the applicant's submitted lifetime views. It never auto-approves an applicant. Staff review every application and decide whether to approve or reject it.

## Staff review
Staff-only Approve / Reject buttons appear in the configured review channel. On approval, the bot adds the main CC role. It can also add the matching tier role and Verified Creator role if those role IDs are configured.

The bot checks staff membership against configured staff role IDs. Review decisions are stored in SQLite. Existing databases are migrated in place; previous applications are retained.

## Setup
1. Create a bot application in the Discord Developer Portal.
2. Enable Server Members Intent.
3. Invite the bot with bot and applications.commands scopes.
4. Give it View Channels, Send Messages, Embed Links, Read Message History, Use Application Commands and Manage Roles.
5. Put the bot's role above the CC and badge roles.
6. Create the private review channel, staff role(s), and One Touch CC role.
7. Set the environment variables below on your hosting service.

## Environment variables
- DISCORD_TOKEN — secret bot token. Never commit or share it.
- DISCORD_CLIENT_ID — Discord application ID.
- DISCORD_GUILD_ID — One Touch server ID.
- STAFF_ROLE_IDS — comma-separated authorised staff role IDs.
- CC_ROLE_ID — role granted to approved creators.
- APPLICATION_CHANNEL_ID — private staff review channel.
- LOG_CHANNEL_ID — optional decision log channel.
- CC_BADGE_ROLE_IDS — optional comma-separated TIER:ROLE_ID pairs, e.g. BRONZE:123,SILVER:456.
- VERIFIED_CREATOR_ROLE_ID — optional role for approved applicants with at least 1,000 followers.
- DB_PATH — optional path for the persistent SQLite database.

## Run
Requires Node.js 20+ and persistent disk storage.

    npm install
    npm run register
    npm start

Do not use an ephemeral filesystem for SQLite, or applications may be lost after a restart.

## Important
- This Discord bot is separate from the native Quest game.
- It is not online until a Discord app is configured, environment variables are set, commands are registered and the process is deployed.
- Follower and view counts are applicant-submitted information. Staff should check the supplied public video links before approving.
- Never paste a bot token into chat, screenshots, GitHub or public channels. If exposed, reset it in the Developer Portal.
