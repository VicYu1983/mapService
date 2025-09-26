package views;

import haxe.ui.events.UIEvent;
import haxe.ui.containers.dialogs.Dialog;

@:build(haxe.ui.ComponentBuilder.build("assets/fileList-view.xml"))
class FileListView extends Dialog {
	public static inline var EVENT_FILE_LIST_LOAD_CLICK = "onFileListLoadClick";
	public static inline var EVENT_FILE_LIST_SAVE_CLICK = "onFileListSaveClick";
	public static inline var EVENT_FILE_LIST_SAVE_NEW_CLICK = "onFileListSaveNewClick";

	var data = null;

	public function new(data:Dynamic) {
		super();

		this.data = data;

		tv_fileList.onClick = onFileListClick;

		btn_load.onClick = onBtnLoadClick;

		btn_save.onClick = onBtnSaveClick;

		btn_saveNew.onClick = onBtnSaveNewClick;

		updateFileList();
	}

	function updateFileList() {
		tv_fileList.dataSource.clear();

		final map = data.map((item) -> {
			return {
				uid: item.id,
				name: item.fileName,
				path: item.fileUrl
			};
		});
		tv_fileList.dataSource.data = map;
	}

	function onBtnLoadClick(e) {
		dispatch(new UIEvent(EVENT_FILE_LIST_LOAD_CLICK, false, {uid: tf_uid.text}));
		hide();
	}

	function onBtnSaveClick(e) {
		dispatch(new UIEvent(EVENT_FILE_LIST_SAVE_CLICK, false, {uid: tf_uid.text, name: tf_name.text}));
		hide();
	}

	function onBtnSaveNewClick(e) {
		dispatch(new UIEvent(EVENT_FILE_LIST_SAVE_NEW_CLICK, false, {name: tf_name.text}));
		hide();
	}

	function onFileListClick(e) {
		if (tv_fileList.selectedItem != null) {
			final item:{uid:String, name:String, path:String} = tv_fileList.selectedItem;
			tf_uid.text = item.uid;
			tf_name.text = item.name;
			// txt_path.text = item.path;
		}
	}
}
