\# support-triage-guardrails



A lightweight PowerShell support-triage prototype that resolves common requests using local Markdown documentation, with deterministic guardrails for urgent DMs, high-risk topics, and ambiguous requests.



\## Run (Fixture Demo)

Run: pwsh ./Invoke-Triage.ps1



Uses local sample fixtures (`tickets.json`) and Markdown docs (`kb/`)—no live chat or external API wiring.



\## Guardrail Order

1\. \*\*Urgent DM bypass\*\* — escalates immediately when `urgent` is `true` or `channel` is `dm`.

2\. \*\*High-risk topics\*\* — escalates requests mentioning billing, invoices, refunds, admin access, permissions, SSO, or security.

3\. \*\*Local KB match\*\* — deflects routine requests to matching `kb/\*.md` docs; escalates if no match is found.

