$organization = "NeoGamesLtd"
$project = "NeoAppAgile"
$pat = "<PAT_TOKEN>"
$workingHoursInDay = 7
# Authorization Header
$base64AuthInfo = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$($pat)"))
$usHeaders = @{ Authorization = ("Basic {0}" -f $base64AuthInfo) }
$taskHeaders = @{ Authorization = ("Basic {0}" -f $base64AuthInfo); "Content-Type" = "application/json-patch+json" }

#Write-Output "Base64AuthInfo : " $base64AuthInfo

# API call to create the task
$taskUrl = 'https://dev.azure.com/NeoGamesLtd/NeoAppAgile/_apis/wit/workitems/$Task?api-version=7.0'
#Write-Host "URL - "$taskUrl

# Prompt the user for input
$inputUserStorys = Read-Host "Enter user story (For Multiple user story use comma separated)."

ForEach ($item in $inputUserStorys.Split(",")) {

	$usUrl = "https://dev.azure.com/$organization/$project/_apis/wit/workitems/$item"
	#Write-Host "URL - " $usUrl
	
	$response = Invoke-RestMethod -Uri $usUrl -Method Get -Headers $usHeaders -ContentType "application/json"

	if ($response -ne $null) {
		$usId = $response.id
		$usTitle = $response.fields.'System.Title'
		$usAreaPath = $response.fields.'System.AreaPath'
		$usIterationPath = $response.fields.'System.IterationPath'
		$usTeamProject = $response.fields.'System.TeamProject'
		$usDescription = $response.fields.'System.Description'
		$usPriority = $response.fields.'Microsoft.VSTS.Common.Priority'
		$usState = $response.fields.'System.State'
		$usNetEstimation = $response.fields.'NG.NetEstimation'
		$usDBAEstimation = $response.fields.'NG.DBAEstimation'
		$usFrontendEstimation = $response.fields.'NG.FrontendEstimation'
		$usQAEstimation = $response.fields.'NG.QAEstimation'
		
        # Write-Host "User Story ID: " $usId
		# Write-Host "User Story Title: " $usTitle
		# #Write-Host "User Story Description: " $response.fields.'System.Description'
		# Write-Host "User Story State: " $usState
		# Write-Host "User Story AssignedTo: " $response.fields.'System.AssignedTo'
		# write-host "user story ng.netestimation: " $usnetestimation
		# write-host "user story ng.dbaestimation: " $usdbaestimation
		# write-host "user story ng.frontendestimation: " $usfrontendestimation
		# write-host "user story ng.qaestimation: " $usqaestimation
		
		if ((![string]::IsNullOrEmpty($usNetEstimation)) -and ($usNetEstimation -gt 0)) {
			#Create the task JSON payload
			$taskPayload = @(
				@{
					"op" = "add"
					"path" = "/fields/System.Title"
					"value" = "DotNet : " + $usTitle
				},
				@{
					"op" = "add"
					"path" = "/fields/System.AreaPath"
					"value" = $usAreaPath
				},
				@{
					"op" = "add"
					"path" = "/fields/System.IterationPath"
					"value" = $usIterationPath
				},
				@{
					"op" = "add"
					"path" = "/fields/System.TeamProject"
					"value" = $usTeamProject
				},
				@{
					"op" = "add"
					"path" = "/fields/System.Description"
					"value" = $usDescription
				},
				@{
					"op" = "add"
					"path" = "/fields/Microsoft.VSTS.Common.Priority"
					"value" = $usPriority
				},
				@{
					"op" = "add"
					"path" = "/fields/Microsoft.VSTS.Scheduling.RemainingWork"
					"value" = $usNetEstimation * $workingHoursInDay
				},
				@{
					"op" = "add"
					"path" = "/fields/Microsoft.VSTS.Scheduling.OriginalEstimate"
					"value" = $usNetEstimation * $workingHoursInDay
				},
				# Create the parent-child link to the user story
				@{
					op = "add"
					path = "/relations/-"
					value = @{
						rel = "System.LinkTypes.Hierarchy-Reverse"
						url = "https://dev.azure.com/NeoGamesLtd/_apis/wit/workItems/$usId"
						attributes = @{ comment = "Linking task to user story" }
					}
				}
			)

			# Convert to JSON
			$jsonPayload = $taskPayload | ConvertTo-Json -Depth 10
			#Write-Host "JSON Payload - " $jsonPayload
			
			Write-Host "Creating Task"
			$taskResponse = Invoke-RestMethod -Uri $taskUrl -Method Post -Headers $taskHeaders -Body $jsonPayload
		
			
			if ($taskResponse -ne $null) {
				Write-Host "Task '$($taskResponse.fields.'System.Title')' created successfully with ID: $($taskResponse.id)"
			} else {
				Write-Host "Failed to create task '$($taskTitle)'"
			}
		} else {
			Write-Host "Not valid Net Estimation : " $usNetEstimation
		}
		
		if ((![string]::IsNullOrEmpty($usDBAEstimation)) -and ($usDBAEstimation -gt 0)) {
			#Create the task JSON payload
			$taskPayload = @(
				@{
					"op" = "add"
					"path" = "/fields/System.Title"
					"value" = "DBA : " + $usTitle
				},
				@{
					"op" = "add"
					"path" = "/fields/System.AreaPath"
					"value" = $usAreaPath
				},
				@{
					"op" = "add"
					"path" = "/fields/System.IterationPath"
					"value" = $usIterationPath
				},
				@{
					"op" = "add"
					"path" = "/fields/System.TeamProject"
					"value" = $usTeamProject
				},
				@{
					"op" = "add"
					"path" = "/fields/System.Description"
					"value" = $usDescription
				},
				@{
					"op" = "add"
					"path" = "/fields/Microsoft.VSTS.Common.Priority"
					"value" = $usPriority
				},
				@{
					"op" = "add"
					"path" = "/fields/Microsoft.VSTS.Scheduling.RemainingWork"
					"value" = $usDBAEstimation * $workingHoursInDay
				},
				@{
					"op" = "add"
					"path" = "/fields/Microsoft.VSTS.Scheduling.OriginalEstimate"
					"value" = $usDBAEstimation * $workingHoursInDay
				},
				# Create the parent-child link to the user story
				@{
					op = "add"
					path = "/relations/-"
					value = @{
						rel = "System.LinkTypes.Hierarchy-Reverse"
						url = "https://dev.azure.com/NeoGamesLtd/_apis/wit/workItems/$usId"
						attributes = @{ comment = "Linking task to user story" }
					}
				}
			)

			# Convert to JSON
			$jsonPayload = $taskPayload | ConvertTo-Json -Depth 10
			#Write-Host "JSON Payload - " $jsonPayload
			
			Write-Host "Creating Task"
			$taskResponse = Invoke-RestMethod -Uri $taskUrl -Method Post -Headers $taskHeaders -Body $jsonPayload
		
			
			if ($taskResponse -ne $null) {
				Write-Host "Task '$($taskResponse.fields.'System.Title')' created successfully with ID: $($taskResponse.id)"
			} else {
				Write-Host "Failed to create task '$($taskTitle)'"
			}
		} else {
			Write-Host "Not valid DBA Estimation : $($dbaEstimation)"
		}
		
    } else {
        Write-Host "Failed to fetch User Story ID : $item"
    }
	
}
