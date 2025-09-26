package commands;

import haxe.Log;

class CommandManager {
	private static var instance = new CommandManager();

	public static function getInstance() {
		return instance;
	}

	private function new() {}

	private var historyList:Array<ACommand> = [];
	private var currentId = 0;
	private var isUndo = false;
	private var historyMax = 30;

	public function addCommand(command:ACommand) {
		command.redo();

		// undo后，再操作
		if (isUndo) {
			historyList = historyList.slice(0, currentId);
		}

		if (historyList.length > historyMax) {
			historyList.shift();
		}

		historyList.push(command);
		currentId = historyList.length - 1;

		isUndo = false;
	}

	public function redo() {
		if (!isUndo) {
			currentId++;
			currentId = Math.floor(Math.min(historyList.length - 1, currentId));
		}

		if (isInvalidId())
			return;
		historyList[currentId].redo();
		isUndo = false;
	}

	public function undo() {
		if (isUndo) {
			currentId--;
			currentId = Math.floor(Math.max(0, currentId));
		}

		if (isInvalidId())
			return;
		historyList[currentId].undo();
		isUndo = true;
	}

	private function isInvalidId() {
		return historyList.length < 1 || currentId < 0 || currentId > historyList.length - 1;
	}
}
