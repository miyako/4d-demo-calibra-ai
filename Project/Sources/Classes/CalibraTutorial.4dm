// CalibraTutorial
// Guided walkthrough of the sample jobs. Progress is a user preference (a small JSON file in
// the user's preferences folder). It never touches business records, so replaying or
// skipping the tutorial cannot change a job, a reading or a certificate.

Class constructor

// Step titles and instructions, in English. Job numbers refer to the seeded demonstration data.
Function steps() : Collection
	var $steps : Collection
	$steps:=New collection
	$steps.push({title: "1 of 5 · The job list"; body: "Each row is a calibration job, newest first. JOB-2026-0412 has all five readings and passes. Select it to see its points."})
	$steps.push({title: "2 of 5 · An incomplete job"; body: "Select JOB-2026-0410. Points 4 and 5 have no reading, so the outcome is 'incomplete'. Try Certify job: it is refused and names the missing points."})
	$steps.push({title: "3 of 5 · An expired reference"; body: "Select JOB-2026-0411. Every reading is in, but its reference calibrator certificate expired on 2026-11-30. Certification is refused for that reason."})
	$steps.push({title: "4 of 5 · Issue a certificate"; body: "Select JOB-2026-0412 and press Certify job. A numbered certificate is written together with the status change and the next due date. The job is then read-only."})
	$steps.push({title: "5 of 5 · Replay"; body: "Certified jobs cannot be changed. A correction needs a new job. Press Start over at any time to replay this tutorial; your records are never changed by it."})
	return $steps

Function stepCount() : Integer
	return This.steps().length

// Keeps a step number inside 1 ... stepCount.
Function clamp($step : Integer) : Integer
	If ($step<1)
		return 1
	End if
	If ($step>This.stepCount())
		return This.stepCount()
	End if
	return $step

// Where progress is stored. Defaults to the user's preferences folder, not the database.
Function progressFile($folder : 4D.Folder) : 4D.File
	var $target : 4D.Folder
	If ($folder#Null)
		$target:=$folder
	Else
		$target:=Folder(fk user preferences folder).folder("Calibra")
	End if
	$target.create()
	return $target.file("tutorial-progress.json")

// Returns the saved step (1 when none is saved).
Function loadStep($folder : 4D.Folder) : Integer
	var $file : 4D.File
	var $saved : Object
	$file:=This.progressFile($folder)
	If (Not($file.exists))
		return 1
	End if
	$saved:=JSON Parse($file.getText())
	return This.clamp(Num($saved.step))

Function saveStep($step : Integer; $folder : 4D.Folder)
	var $file : 4D.File
	$file:=This.progressFile($folder)
	$file.setText(JSON Stringify({step: This.clamp($step)}))
