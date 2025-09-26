package unitTest.testCase;

class ChangeToRoomModeCase extends ATestCase{
    

    // function getCaseName():String {
    //     return "測試切換編輯模式到場所";
    // }

    function test():Bool {
        mainView.hotkeyCompo.changeToRoomMode();
        return mainView.opt_roomMode.value;
    }

    function testUndo():Bool {
        return !mainView.opt_roomMode.value;
    }

    function testRedo():Bool {
        return mainView.opt_roomMode.value;
    }
}