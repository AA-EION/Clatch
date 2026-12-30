# Security

## Supported versions

Only the latest release receives security fixes. Update before reporting.

## Reporting a vulnerability

**Do not open a public issue for a security problem.** On this repository, open the **Security** tab and click
**Report a vulnerability**. If you cannot use GitHub, write to
[contactus@issensoftware.com](mailto:contactus@issensoftware.com) with "Clatch security" in the subject.

Include the affected version, your system, the steps to reproduce it and what someone could do with it.

## What counts as a vulnerability

- Clatch reading, logging or sending a credential or a sign-in link.
- A `clatch://` or `claude://` link, or another program, making Clatch run something, or send a sign-in to the wrong
  profile.
- Moving, overwriting or deleting files outside Claude's and Clatch's own folders.

## What does not

- Another program that already runs as your user reading Claude's data. Any program can do that, with or without Clatch.
- Problems in Claude Desktop itself. Report those to Anthropic.
