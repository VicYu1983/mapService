package utils;

import haxe.Constraints.Constructible;

@:generic
class Pool<T:Constructible<Void->Void>> {
	public var nodes:Array<T> = [];

	public function new() {}

	public function require():T {
		if (nodes.length > 0) {
			return nodes.pop();
		}
		return new T();
	}

	public function release(node:T) {
		nodes.push(node);
	}
}
