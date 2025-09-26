package unitTest.testCase;

import haxe.Exception;
import haxe.ui.events.MouseEvent;
import haxe.ui.events.UIEvent;

class EditAreaCase extends ATestCase{
    

    // function getCaseName():String {
    //     return "測試修改區域";
    // }

    function test():Bool {
        mainView.tv_areaList.selectedIndex = 0;

		var area = mainModel.getAreaByUID(mainView.tv_areaList.selectedItem.uid);
		area.floor = 99;

		final event = new UIEvent(MouseEvent.CLICK, false, area);
		mainView.onEditAreaBtnConfirmClick(event);

		final area = mainModel.getAreaByUID(mainView.tv_areaList.selectedItem.uid);
        return area.floor == 99;
    }

    function testUndo():Bool {
        final area = mainModel.getAreaByUID(mainView.tv_areaList.selectedItem.uid);
		return area.floor == 1;
    }

    function testRedo():Bool {
        final area = mainModel.getAreaByUID(mainView.tv_areaList.selectedItem.uid);
		return area.floor == 99;
    }
}