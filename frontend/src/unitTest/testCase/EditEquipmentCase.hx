package unitTest.testCase;

import Define.Equipment;
import haxe.ui.events.MouseEvent;
import haxe.ui.events.UIEvent;

class EditEquipmentCase extends ATestCase {
	// function getCaseName():String {
	// 	return "測試修改設備";
	// }

	function test():Bool {
		// 修改設備
		var equip = mainModel.getEquipmentByUID(mainView.tv_equipmentList.selectedItem.uid);
		equip.name = "edit name";
		equip.x = 300;
		equip.y = 300;

		final model = new Map<String, Equipment>();
		model.set(equip.uid, equip);

		final event = new UIEvent(MouseEvent.CLICK, false, [model, true, [], [], []]);
		mainView.onEditEquipmentConfirmClick(event);

		equip = mainModel.getEquipmentByUID(equip.uid);

		mainView.tv_equipmentList.selectedIndex = 0;
		return equip.name == "edit name" && equip.x == 300 && equip.y == 300;
	}

	function testUndo():Bool {
		final equip = mainModel.getEquipmentByUID(mainView.tv_equipmentList.selectedItem.uid);
		return equip.name != "edit name" && equip.x == 0 && equip.y == 0;
	}

	function testRedo():Bool {
		var equip = mainModel.getEquipmentByUID(mainView.tv_equipmentList.selectedItem.uid);
		return equip.name == "edit name" && equip.x == 300 && equip.y == 300;
	}
}
