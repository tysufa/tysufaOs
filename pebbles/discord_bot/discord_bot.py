import os
import discord
from discord import app_commands


def load_token() -> str:
    token_file = os.getenv("DISCORD_TOKEN_FILE")
    if not token_file and (cred_dir := os.getenv("CREDENTIALS_DIRECTORY")):
        token_file = os.path.join(cred_dir, "discord-token")

    if token_file:
        with open(token_file, "r", encoding="utf-8") as f:
            token = f.read().strip()
    else:
        token = (os.getenv("DISCORD_TOKEN") or "").strip()

    if not token:
        raise RuntimeError(
            "Missing Discord token (set DISCORD_TOKEN_FILE or DISCORD_TOKEN)"
        )
    return token


class MyBot(discord.Client):
    def __init__(self):
        # Intents are required for reading history and message content
        intents = discord.Intents.default()
        intents.message_content = True
        super().__init__(intents=intents)

        # The tree holds all the slash commands
        self.tree = app_commands.CommandTree(self)

    async def setup_hook(self):
        # This syncs your slash commands with Discord
        # Note: In a real bot, global sync can take up to 1 hour.
        await self.tree.sync()


client = MyBot()


@client.event
async def on_ready():
    print(f"Logged in as {client.user} (ID: {client.user.id})")
    print("------")


# --- SLASH COMMAND ---
@client.tree.command(
    name="super", description="Dit que c'est super pour le dernier message"
)
async def super_slash(interaction: discord.Interaction):
    # We look for the last message in the channel
    # Limit=1 because the slash command itself doesn't count as a "message" in history
    messages = []
    async for msg in interaction.channel.history(limit=1):
        messages.append(msg)

    if len(messages) > 0:
        previous_user = messages[0].author.display_name
        await interaction.response.send_message(f"c'est super {previous_user}")
    else:
        await interaction.response.send_message("Je ne vois aucun message récent !")


# --- TEXT COMMAND (Keeping your old one) ---
@client.event
async def on_message(message):
    if message.author == client.user:
        return

    if message.content.startswith("!super"):
        messages = []
        async for msg in message.channel.history(limit=2):
            messages.append(msg)

        if len(messages) > 1:
            previous_user = messages[1].author.display_name
            await message.channel.send(f"c'est super {previous_user}")


client.run(load_token())
