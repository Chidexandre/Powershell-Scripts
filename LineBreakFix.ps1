# Define file paths

$filePath = "C:\Users\YourFilepath\Desktop\CTR SCRIPTS\ctr.csv"  # Replace with your actual file path

$outputPath = "C:\Users\YourFilepath\Desktop\CTR SCRIPTS\fixed_file.csv"  # Path for the output file

$logPath = "C:\Users\YourFilepath\Desktop\CTR SCRIPTS\process_log.txt"  # Path for the log file

# Open the input and output files

$reader = [System.IO.StreamReader]::new($filePath)

$writer = [System.IO.StreamWriter]::new($outputPath, $false, [System.Text.Encoding]::UTF8)

$logWriter = [System.IO.StreamWriter]::new($logPath, $false, [System.Text.Encoding]::UTF8)

# Initialize variables

$tempLine = ""

$pattern = '"10","E"'

$lineCountBefore = 0

$lineCountAfter = 0

$lineNumber = 0

$isFirstLine = $true

$logWriter.WriteLine("Log of Line Break Fixes")

$logWriter.WriteLine("=======================")

try {

    while ($null -ne ($line = $reader.ReadLine())) {

        $lineNumber++

        $lineCountBefore++

        if ($isFirstLine) {

            # Write the first line as is

            $writer.WriteLine($line)

            $lineCountAfter++

            $isFirstLine = $false

        } elseif ($line.StartsWith($pattern)) {

            if ($tempLine -ne "") {

                $writer.WriteLine($tempLine)

                $lineCountAfter++

            }

            $tempLine = $line.Trim()

        } else {

            $logWriter.WriteLine("Line ${lineNumber}: Line break detected and fixed.")

            $tempLine += " " + $line.Trim()

        }

    }

    # Append the last accumulated line

    if ($tempLine -ne "") {

        $writer.WriteLine($tempLine)

        $lineCountAfter++

    }

}

finally {

    $reader.Close()

    $writer.Close()

    $logWriter.WriteLine("=======================")

    $logWriter.WriteLine("Total lines before fix: ${lineCountBefore}")

    $logWriter.WriteLine("Total lines after fix: ${lineCountAfter}")

    $logWriter.Close()

}

Write-Host "Line breaks fixed and written to $outputPath"

Write-Host "Log written to $logPath"
 