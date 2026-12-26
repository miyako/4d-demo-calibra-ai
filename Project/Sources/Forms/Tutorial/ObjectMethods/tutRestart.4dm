// Start over: back to step 1. Business records are not touched.
var $tutorial : cs.CalibraTutorial
$tutorial:=cs.CalibraTutorial.new()
Form.step:=1
$tutorial.saveStep(Form.step; Null)
OBJECT SET TITLE(*; "tutTitle"; Form.steps[Form.step-1].title)
OBJECT SET TITLE(*; "tutBody"; Form.steps[Form.step-1].body)
