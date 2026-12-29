# Contributing

Start with a reproducible observation. Include version, aircraft class, seat, role, provider versions, server type, expected behaviour, actual behaviour and the smallest sequence that demonstrates the difference. Redact account names, identifiers, paths, addresses and player data. Keep raw logs and recordings private.

Discuss changes to the approved handling model or third-party requirements before implementation. For a focused patch, explain the cause, list affected consumers and include a regression check. Preserve the permanent MVP tag. Keep diagnostic missions separate from the game PBO. Run [source checks](docs/Build.md) and the affected [engine tests](docs/Testing.md). Identify scripted and human observations explicitly.

Use the SLPO namespace, validate requests on the server and perform local effects on the appropriate owner. Include negative, interruption and late-join cases. For presentation changes check both doors, both camera modes and a remote observer.

See [rights](RIGHTS.md) before proposing code or assets. No general license has been granted. Agree on permissions with the owner before submitting work. Do not include extracted assets, proprietary tools, generated packages, signatures, keys or credentials.
