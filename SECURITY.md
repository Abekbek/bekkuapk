# Security Policy

## Supported Versions

Only the latest commit on the `main` branch is actively supported with security updates.

## Reporting a Vulnerability

If you discover a security vulnerability in this project, please **do not** open a public GitHub issue with sensitive details.

Instead, report it privately via GitHub Security Advisories (**Security -> Advisories -> Report a vulnerability**) or contact the repository maintainer directly.

Please include:
- A description of the vulnerability and its potential impact
- Steps to reproduce or a minimal proof of concept
- Any suggested remediation if known

## Security Hygiene

- Never commit API keys, signing keystores (`*.jks`, `*.keystore`), `key.properties`, `google-services.json`, `GoogleService-Info.plist`, or `.env` files.
- Network image URLs must use `https://` only.
