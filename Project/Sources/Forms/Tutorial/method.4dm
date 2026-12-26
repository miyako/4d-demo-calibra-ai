// Tutorial form method: shows the saved step. Progress is saved by each button.

If (FORM Event.code=On Load)
	var $tutorial : cs.CalibraTutorial
	$tutorial:=cs.CalibraTutorial.new()
	Form.step:=$tutorial.loadStep(Null)
	Form.steps:=$tutorial.steps()
	OBJECT SET TITLE(*; "tutTitle"; Form.steps[Form.step-1].title)
	OBJECT SET TITLE(*; "tutBody"; Form.steps[Form.step-1].body)
End if
