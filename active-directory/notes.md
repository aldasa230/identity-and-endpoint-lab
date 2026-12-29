Why did param give an error?
I put Import-Module above it. PowerShell only treats param as the script's input if it comes first, so it thought param was a command and said "not recognized". I fixed it by moving param to line 1.

What went wrong the second time I offboarded John?
The script didn't crash, but it ran again as if he had never been offboarded. It printed the same messages and replaced the original disabled date with a new one.

What did I decide should happen instead, and why?
If the user is already offboarded, the script says so and stops. That keeps the original date, which is the record of when their access was cut off.

Why check the Disabled Users folder and not just whether the account is disabled?
Disabling is one of the first steps, and moving the user is the last. If the script failed halfway, the account would be disabled but could still be in its groups. Checking the folder means the script only skips people who were completely finished.