package web;

import js.html.Element;
import js.Browser;

class Dom {
	public static function el(tag:String, ?cls:String, ?text:String):Element {
		final e = Browser.document.createElement(tag);
		if (cls != null) e.className = cls;
		if (text != null) e.textContent = text;
		return e;
	}

	public static function clear(e:Element):Void {
		e.textContent = "";
	}

	public static function removeAllChildren(e:Element):Void {
		while (e.firstChild != null) e.removeChild(e.firstChild);
	}
}
