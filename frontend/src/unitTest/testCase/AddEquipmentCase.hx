package unitTest.testCase;

import js.html.CustomEvent;
import haxe.ui.events.MouseEvent;

class AddEquipmentCase extends ATestCase{
    // function getCaseName():String {
    //     return "測試新增設備";
    // }

    function test():Bool {
        // 新增設備
        final mouseEvent = new CustomEvent(MouseEvent.MOUSE_UP, {detail: {x: 0, y: 0}});
		mainView.onBoxPointerContainerMouseUp(mouseEvent);

        return mainView.tv_equipmentList.dataSource.size == 1;
    }

    function testUndo():Bool {
        return mainView.tv_equipmentList.dataSource.size == 0;
    }

    function testRedo():Bool {
        return mainView.tv_equipmentList.dataSource.size == 1;
    }
}