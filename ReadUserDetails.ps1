# Define variables
$organization = "your_organization" # Replace with your Azure DevOps organization
$pat = "your_personal_access_token"   # Replace with your PAT

# Create a base64-encoded authorization header
$base64AuthInfo = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$pat"))

# Define the REST API URL to get the logged-in user details
$url = "https://dev.azure.com/$organization/_apis/profile/profiles/me?api-version=6.0"

# Make the REST API call
$response = Invoke-RestMethod -Uri $url -Method Get -Headers @{Authorization=("Basic {0}" -f $base64AuthInfo)}

# Output the user details
Write-Output "ID: $($response.id)"
Write-Output "Display Name: $($response.displayName)"
Write-Output "Email: $($response.mailAddress)"
Write-Output "State: $($response.state)"