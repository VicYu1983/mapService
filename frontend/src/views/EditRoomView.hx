package views;

import utils.Tool;
import haxe.macro.Expr.TypePath;
import haxe.ui.events.UIEvent;
import Define.Room;
import haxe.ui.containers.dialogs.Dialog;

@:build(haxe.ui.ComponentBuilder.build("assets/editRoom-view.xml"))
class EditRoomView extends Dialog {
	public static var ON_CONFIRM_CLICK = "ON_CONFIRM_CLICK";

	@:isVar
	public var model(default, set):Map<String, Room>;

	var batchMode = false;

	public function set_model(model:Map<String, Room>) {
		this.model = model;

		batchMode = (Tool.getMapLength(model) > 1);
		title = batchMode ? "批量編輯場所" : "編輯場所";

		if (batchMode) {
			opt_batch.show();

			var names = "";
			final iter = model.iterator();
			while (iter.hasNext()) {
				final m = iter.next();
				names += m.name + "\n";
			}
			lbl_uid.text = "所選場所: \n" + names;
			pro_name.value = "";
			pro_pos_x.value = 0;
			pro_pos_y.value = 0;
		} else {
			opt_batch.hide();

			final m = model.iterator().next();
			lbl_uid.text = m.uid;
			pro_name.value = m.name;
			pro_pos_x.value = m.x;
			pro_pos_y.value = m.y;
		}

		return model;
	}

	override function show() {
		super.show();

		MainModel.getInstance().isHotkeyEnabled = false;
	}

	override function hide() {
		super.hide();

		MainModel.getInstance().isHotkeyEnabled = true;
	}

	public function new() {
		super();

		btn_confirm.onClick = onBtnConfirmClick;
	}

	function onBtnConfirmClick(e) {
		final iter = model.iterator();
		while (iter.hasNext()) {
			final m = iter.next();
			final needEditName = !batchMode || batchMode && chk_name.value;
			if (needEditName) {
				m.name = pro_name.value;
			}

			final needEditPos = !batchMode || batchMode && chk_pos.value;
			if (needEditPos) {
				m.x = pro_pos_x.value;
				m.y = pro_pos_y.value;
			}
		}

		// if (batchMode) {
		// 	while(model.iterator().hasNext()){

		// 	}
		// } else {
		// 	final m = model.iterator().next();
		// 	m.name = pro_name.value;
		// 	m.x = pro_pos_x.value;
		// 	m.y = pro_pos_y.value;
		// }

		dispatch(new UIEvent(ON_CONFIRM_CLICK, false, model));

		hide();
	}
}
