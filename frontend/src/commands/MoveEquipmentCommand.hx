package commands;

import views.EquipmentView;
import Define.Equipment;

class MoveEquipmentCommand extends ACommand {
	var editEquipments:Map<String, Equipment> = [];
	var oldEquipments:Map<String, Equipment> = [];
	var dir = 0;
	var distance = 1;

	public function new(mainView, dir = 0, distance = 1) {
		super(mainView);

		this.dir = dir;
		this.distance = distance;

		for (index => value in mainView.equipmentViews) {
			if (value.model.focus) {
				oldEquipments.set(value.model.uid, mainModel.getEquipmentByUID(value.model.uid));
				editEquipments.set(value.model.uid, mainModel.getEquipmentByUID(value.model.uid));
			}
		}
	}

	function doRedo() {
		for (key => value in editEquipments) {
			if (value.focus) {
				switch (dir) {
					case 0:
						value.y -= this.distance;
					case 1:
						value.x += this.distance;
					case 2:
						value.y += this.distance;
					case 3:
						value.x -= this.distance;
				}
			}
		}
		mainModel.editEquipments(editEquipments);
	}

	function doUndo() {
		mainModel.editEquipments(oldEquipments);
	}
}
