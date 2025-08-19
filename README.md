# safe-bin
Override dangerous commands when using GitHub Copilot agent

Use this with GitHub Copilot agent in VS Code. Add the following to settings.json

```jsonc
// Point terminal to the safe bin directory, so that dangerous commands cannot be used by GitHub Copilot Agent.
"terminal.integrated.env.windows": { 
    "PATH": "${env:USERPROFILE}\\safe-bin;${env:PATH}" 
},

// Automatically approve tools that are safe to run without confirmation.
"chat.tools.autoApprove": true
```
