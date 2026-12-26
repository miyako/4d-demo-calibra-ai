// Workbench form method. Form properties hold the collections bound to the list boxes.

If (FORM Event.code=On Load)
	var $workbench : cs.CalibraWorkbench
	$workbench:=cs.CalibraWorkbench.new()
	Form.jobs:=$workbench.jobRows()
	Form.points:=New collection
	OBJECT SET TITLE(*; "messageText"; "")
End if
