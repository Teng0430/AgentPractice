---
description: Generate script base on the steps given by the user.
---

## Step by Step Procedure

Follow this steps when generating the script.

Load skill first:
skill ({name})

### Step 1:

Create parameter for option to install

### Step 2:

Create Variables for tool listing and for pass and fail flag.

### Step 3:

- Display Toolcheck script message then loop through all the tool list.
- Run check version in each tool.
- Check `node`first.
- Check if the tool in npm then if fails run `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser`
- If check failed, install the tool.
- For uv installation use this: `powershell -c "irm https://astral.sh/uv/install.ps1 | iex"`
- When tool in installing, display the log on screen to identify the progress or if installation was completed.
