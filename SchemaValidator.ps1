# Define the paths for the folder containing the XML files and the XSD schema file

$xmlFolderPath = "C:\Users\YourFilepath\Desktop\CTR SCRIPTS\Bkp"  # Replace with your XML folder path

$xsdFilePath = "C:\Users\YourFilepath\Desktop\CTR SCRIPTS\goAMLSchema1.xsd"  # Replace with your XSD file path

# Load the XSD schema

$schemaSet = New-Object System.Xml.Schema.XmlSchemaSet

$schemaSet.Add([System.Xml.Schema.XmlSchema]::Read([System.IO.File]::OpenRead($xsdFilePath), $null))

# Create an event handler to capture validation errors or warnings

$validationEventHandler = {

    param($sender, $e)

    $message = ""

    if ($e.Severity -eq [System.Xml.Schema.XmlSeverityType]::Error) {

        $message = "Error: $($e.Message)"

        $global:hasErrors = $true  # Set flag if an error occurs

    } else {

        $message = "Warning: $($e.Message)"

    }

    # Append the validation result to the current XML file log file only if there's an error

    if ($global:hasErrors) {

        $currentLogFile = "$($xmlFile.FullName)_validation_results.txt"

        Add-Content -Path $currentLogFile -Value "$($e.SourceUri): $message"

    }

}

# Get all XML files from the specified folder

$xmlFiles = Get-ChildItem -Path $xmlFolderPath -Filter "*.xml"

# Loop through each XML file and validate it

foreach ($xmlFile in $xmlFiles) {

    Write-Host "Validating: $($xmlFile.FullName)"

    try {

        # Reset the error flag before validating the new file

        $global:hasErrors = $false

        # Load the XML document

        [xml]$xmlDocument = Get-Content -Path $xmlFile.FullName

        # Ensure the XML document is properly loaded

        if ($xmlDocument -eq $null) {

            Write-Host "Failed to load the XML document for: $($xmlFile.FullName)"

            continue

        }

        # Set the schema for validation

        $xmlDocument.Schemas = $schemaSet

        # Validate the XML file

        $xmlDocument.Validate($validationEventHandler)

        # If there were errors, log the validation complete message

        if ($global:hasErrors) {

            Add-Content -Path "$($xmlFile.FullName)_validation_results.txt" -Value "$($xmlFile.Name) validation complete with errors."

            Write-Host "Validation complete for: $($xmlFile.FullName). Results saved in $currentLogFile"

        } else {

            Write-Host "No errors found for: $($xmlFile.FullName). No log file created."

        }

    }

    catch {

        Write-Host "Failed to validate $($xmlFile.Name). Check the error message for details."

    }

}

Write-Host "Bulk validation completed. Results are saved individually for each file with errors."
 