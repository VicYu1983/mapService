package unitTest.testCase;

class ChangeToEquipmentModeCase extends ATestCase{
    

    // function getCaseName():String {
    //     return "測試切換編輯模式到設備";
    // }

    function test():Bool {
        mainView.hotkeyCompo.changeToEquipmentMode();
        return mainView.opt_equipmentMode.value;
    }

    function testUndo():Bool {
        return !mainView.opt_equipmentMode.value;
    }

    function testRedo():Bool {
        return mainView.opt_equipmentMode.value;
    }
}