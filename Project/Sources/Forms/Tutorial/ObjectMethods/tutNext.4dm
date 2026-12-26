// Next: following step, saved as progress.
var $tutorial : cs.CalibraTutorial
$tutorial:=cs.CalibraTutorial.new()
Form.step:=$tutorial.clamp(Form.step+1)
$tutorial.saveStep(Form.step; Null)
OBJECT SET TITLE(*; "tutTitle"; Form.steps[Form.step-1].title)
OBJECT SET TITLE(*; "tutBody"; Form.steps[Form.step-1].body)
