package web;

import js.html.Element;
import js.html.InputElement;
import core.math.AppModel;
import core.math.SolveStatus;
import core.math.SolveResult;
import core.math.Step;
import core.math.Intent;

class Renderer {
	public final root:Element;

	final form:Element;
	final input:InputElement;
	final submitBtn:Element;
	final spinner:Element;

	final idleScreen:Element;
	final resultScreen:Element;
	final stepsContainer:Element;
	final resultDisplay:Element;
	final statusBadge:Element;
	final errorDisplay:Element;

	var onIntent:Intent->Void;

	public function new(mount:Element, dispatch:Intent->Void) {
		onIntent = dispatch;
		root = mount;
		root.className = "app";

		final header = Dom.el("header", "header");
		final logo = Dom.el("div", "logo", "\u222B");
		final title = Dom.el("div", "title");
		final h1 = Dom.el("h1", "", "haxe math");
		final subtitle = Dom.el("p", "subtitle", "verified symbolic computation");
		title.appendChild(h1);
		title.appendChild(subtitle);
		header.appendChild(logo);
		header.appendChild(title);
		root.appendChild(header);

		final main = Dom.el("main", "main");
		root.appendChild(main);

		idleScreen = Dom.el("div", "screen idle-screen");
		final hero = Dom.el("div", "hero");
		final heroIcon = Dom.el("div", "hero-icon", "\u03A3");
		final heroTitle = Dom.el("h2", "hero-title", "haxe math");
		final heroDesc = Dom.el("p", "hero-desc");
		heroDesc.textContent = "type a math problem \u2014 i'll solve it step by step\nand verify every expression";
		hero.appendChild(heroIcon);
		hero.appendChild(heroTitle);
		hero.appendChild(heroDesc);
		idleScreen.appendChild(hero);
		main.appendChild(idleScreen);

		resultScreen = Dom.el("div", "screen result-screen");
		resultScreen.style.display = "none";

		statusBadge = Dom.el("div", "status-badge");
		resultScreen.appendChild(statusBadge);

		stepsContainer = Dom.el("div", "steps");
		resultScreen.appendChild(stepsContainer);

		resultDisplay = Dom.el("div", "result-box");
		resultScreen.appendChild(resultDisplay);

		errorDisplay = Dom.el("div", "error-box");
		errorDisplay.style.display = "none";
		resultScreen.appendChild(errorDisplay);

		final newBtn = Dom.el("button", "btn new-btn", "new problem");
		newBtn.addEventListener("click", function(_) onIntent(Reset));
		resultScreen.appendChild(newBtn);

		main.appendChild(resultScreen);

		form = Dom.el("form", "solve-form");
		input = cast Dom.el("input", "solve-input");
		input.setAttribute("type", "text");
		input.setAttribute("placeholder", "e.g. solve x\u00B2 + 3x + 2 = 0");
		input.setAttribute("autofocus", "true");
		submitBtn = cast Dom.el("button", "solve-btn", "solve");
		spinner = Dom.el("span", "spinner");
		spinner.style.display = "none";
		submitBtn.appendChild(spinner);

		form.appendChild(input);
		form.appendChild(submitBtn);
		root.appendChild(form);

		form.addEventListener("submit", e -> {
			e.preventDefault();
			final val = StringTools.trim(input.value);
			if (val != "") {
				onIntent(Submit(val));
				input.value = "";
			}
		});

		final footer = Dom.el("footer", "footer", "haxe math \u2014 symPy verified");
		root.appendChild(footer);
	}

	public function update(model:AppModel):Void {
		switch (model.status) {
			case Idle:
				idleScreen.style.display = "";
				resultScreen.style.display = "none";
				errorDisplay.style.display = "none";
				input.disabled = false;
				submitBtn.textContent = "solve";
				spinner.style.display = "none";
				form.classList.remove("loading");

			case Solving:
				idleScreen.style.display = "none";
				resultScreen.style.display = "";
				stepsContainer.textContent = "";
				resultDisplay.textContent = "";
				errorDisplay.style.display = "none";
				input.disabled = true;
				submitBtn.textContent = "";
				spinner.style.display = "inline-block";
				form.classList.add("loading");
				statusBadge.textContent = "solving...";

			case Solved(result):
				input.disabled = false;
				submitBtn.textContent = "solve";
				spinner.style.display = "none";
				form.classList.remove("loading");
				statusBadge.textContent = result.steps.length + " step(s) \u2014 " + result.engine;
				renderSteps(result.steps);
				renderResult(result.result);

			case Error(message):
				input.disabled = false;
				submitBtn.textContent = "solve";
				spinner.style.display = "none";
				form.classList.remove("loading");
				idleScreen.style.display = "none";
				resultScreen.style.display = "";
				errorDisplay.style.display = "";
				errorDisplay.textContent = "\u2716 " + message;
		}
	}

	function renderSteps(steps:Array<Step>):Void {
		Dom.removeAllChildren(stepsContainer);
		for (i in 0...steps.length) {
			final step = steps[i];
			final card = Dom.el("div", "step-card" + (step.verified ? " verified" : ""));
			final hdr = Dom.el("div", "step-header");
			final label = Dom.el("span", "step-label", "step " + (i + 1));
			final badge = Dom.el("span", "badge" + (step.verified ? " badge-ok" : " badge-pending"),
				step.verified ? "\u2713 verified" : "pending");
			hdr.appendChild(label);
			hdr.appendChild(badge);
			card.appendChild(hdr);
			final desc = Dom.el("p", "step-desc", step.label);
			card.appendChild(desc);
			final latex = Dom.el("div", "step-latex", step.latex);
			card.appendChild(latex);
			stepsContainer.appendChild(card);
		}
	}

	function renderResult(latex:String):Void {
		resultDisplay.textContent = latex;
	}
}
