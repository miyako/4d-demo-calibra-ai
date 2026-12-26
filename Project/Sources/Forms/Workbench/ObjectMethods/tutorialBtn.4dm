// Opens the guided tutorial as a non-blocking window, so the operator can follow it
// and still select jobs in the workbench.

var $window : Integer
$window:=Open form window("Tutorial"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("Tutorial"; *)
