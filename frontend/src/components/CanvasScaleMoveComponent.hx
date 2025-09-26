package components;

import interfaces.IEventTarget;
import js.html.CustomEvent;
import js.html.EventTarget;
import haxe.ui.events.MouseEvent;
import haxe.ui.containers.Box;
import haxe.ui.containers.Absolute;

class CanvasScaleMoveComponent implements IEventTarget {

	public static final ON_IMAGE_TRANSFORM = "ON_IMAGE_TRANSFORM";
	public static final ON_SELECTION_BORDER_RESIZE = "ON_SELECTION_BORDER_RESIZE";

	public final evt = new EventTarget();
	public var mouseDownPos(default, never):Array<Float> = [0, 0];
	public var imgTransformParams = [0, 0, 1.0];

	var isMouseRightDown:Bool;
	var outSideView:Absolute;
	var insideView:Box;
	var isMouseLeftDown:Bool = false;

	public function new(outSideView:Absolute, insideView:Box) {
		this.outSideView = outSideView;
		this.insideView = insideView;

		insideView.registerEvent(MouseEvent.MOUSE_DOWN, onBoxPointerContainerMouseDown);
		insideView.registerEvent(MouseEvent.MOUSE_MOVE, onBoxPointerContainerMouseMove);
		insideView.registerEvent(MouseEvent.MOUSE_UP, onBoxPointerContainerMouseUp);

		// 圖片縮放不用考慮圖層問題
		outSideView.registerEvent(MouseEvent.RIGHT_MOUSE_UP, onBoxPointerContainerRightMouseUp);
		outSideView.registerEvent(MouseEvent.RIGHT_MOUSE_DOWN, onBoxPointerContainerRightMouseDown);
		outSideView.registerEvent(MouseEvent.MOUSE_WHEEL, onBoxPointerContainerMouseWheel);
	}

	function onBoxPointerContainerMouseDown(e:MouseEvent) {
		isMouseLeftDown = true;

		final mousePos = {x: Math.floor(e.localX), y: Math.floor(e.localY)};
		evt.dispatchEvent(new CustomEvent(MouseEvent.MOUSE_DOWN, {detail: mousePos}));
	}

	function onBoxPointerContainerRightMouseDown(e:MouseEvent) {
		isMouseRightDown = true;
		mouseDownPos[0] = e.localX;
		mouseDownPos[1] = e.localY;
	}

	function onBoxPointerContainerMouseMove(e:MouseEvent) {
		if (isMouseRightDown) {
			imgTransformParams[0] += -(e.localX - mouseDownPos[0]) * (1 / imgTransformParams[2]);
			imgTransformParams[1] += -(e.localY - mouseDownPos[1]) * (1 / imgTransformParams[2]);
			mouseDownPos[0] = e.localX;
			mouseDownPos[1] = e.localY;
			evt.dispatchEvent(new CustomEvent(ON_IMAGE_TRANSFORM, {detail: imgTransformParams}));
		} else {
			if (isMouseLeftDown) {
				final mousePos = {x: Math.floor(e.localX), y: Math.floor(e.localY)};
				evt.dispatchEvent(new CustomEvent(ON_SELECTION_BORDER_RESIZE, {detail: mousePos}));
			}
		}
	}

	public function onBoxPointerContainerMouseUp(e:MouseEvent) {
		isMouseLeftDown = false;

		final mousePos = {x: Math.floor(e.localX), y: Math.floor(e.localY)};
		evt.dispatchEvent(new CustomEvent(MouseEvent.MOUSE_UP, {detail: mousePos}));
	}

	function onBoxPointerContainerRightMouseUp(e:MouseEvent) {
		isMouseRightDown = false;
	}

	function onBoxPointerContainerMouseWheel(e:MouseEvent) {
		imgTransformParams[2] += e.delta * .2;
		imgTransformParams[2] = Math.max(imgTransformParams[2], 0.2);
		imgTransformParams[2] = Math.min(imgTransformParams[2], 3.0);
		evt.dispatchEvent(new CustomEvent(ON_IMAGE_TRANSFORM, {detail: imgTransformParams}));
	}
}
