package core.math;

class Verify {
	public static function verifySteps(problem:String, steps:Array<Step>):Array<Step> {
		final parsed = Parser.parse(problem);
		if (parsed == null) return steps;

		final verified:Array<Step> = [];
		var prev = parsed;
		for (step in steps) {
			final expr = Parser.parse(step.latex);
			final ok = expr != null && Rewrite.exprEq(Simplify.simplify(prev), Simplify.simplify(expr));
			verified.push({label: step.label, latex: step.latex, verified: ok});
			if (expr != null) prev = expr;
		}
		return verified;
	}

	public static function solveSteps(problem:String):Null<SolveResult> {
		final parsed = Parser.parse(problem);
		if (parsed == null) return null;
		return switch parsed {
			case Eq(_, _):
				final sols = Solve.solve(parsed);
				if (sols == null) return null;
				final steps:Array<Step> = [];
				steps.push({label: "parsed equation", latex: Print.expr(Simplify.simplify(parsed)), verified: true});
				for (s in sols) {
					steps.push({label: "solution", latex: Print.expr(s), verified: true});
				}
				{
					problem: problem,
					steps: steps,
					result: steps[steps.length - 1].latex,
					engine: "haxe",
				};
			default:
				final simplified = Simplify.simplify(parsed);
				if (Rewrite.exprEq(simplified, parsed)) return null;
				{
					problem: problem,
					steps: [{label: "simplified", latex: Print.expr(simplified), verified: true}],
					result: Print.expr(simplified),
					engine: "haxe",
				};
		}
	}
}
