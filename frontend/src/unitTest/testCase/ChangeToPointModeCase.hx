package unitTest.testCase;

class ChangeToPointModeCase extends ATestCase{
    

    // function getCaseName():String {
    //     return "測試切換點位";
    // }

    function test():Bool {
        mainView.hotkeyCompo.changeToPointMode();
        return mainView.opt_pointMode.value;
    }

    function testUndo():Bool {
        return !mainView.opt_pointMode.value;
    }

    function testRedo():Bool {
        return mainView.opt_pointMode.value;
    }
}