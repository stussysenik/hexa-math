package web;

import js.Browser;

class Main {
	static function main() {
		final mount = Browser.document.getElementById("app");
		if (mount == null) return;
		new App(mount);
	}
}
