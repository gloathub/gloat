package main

import (
	"os"
	"strings"
	"github.com/glojurelang/glojure/pkg/glj"
	"github.com/glojurelang/glojure/pkg/javacompat/shutdown"
	"github.com/glojurelang/glojure/pkg/lang"
	_ "GO-MODULE/pkg/PACKAGE-PATH"
YS-IMPORTS
ALL-NS-IMPORTS
)

func main() {
	// Exit the JVM way: INT, TERM and HUP run the java.lang.Runtime
	// shutdown hooks and exit with 128 plus the signal number, and the
	// hooks also run when -main returns or panics. System/exit runs them
	// itself.
	shutdown.InstallTerminator()
	defer shutdown.RunHooks()

	require := glj.Var("clojure.core", "require")
YS-REQUIRES
ALL-NS-REQUIRES
	require.Invoke(lang.NewSymbol("NAMESPACE"))

	// Set up dynamic variables
	alterVarRoot := glj.Var("clojure.core", "alter-var-root")
	constantly := glj.Var("clojure.core", "constantly")

	// Set *ns* to the user's namespace using thread bindings
	nsObj := lang.FindOrCreateNamespace(lang.NewSymbol("NAMESPACE"))
	nsStarVar := glj.Var("clojure.core", "*ns*")
	pushBindings := glj.Var("clojure.core", "push-thread-bindings")
	bindings := lang.NewMap(nsStarVar, nsObj)
	pushBindings.Invoke(bindings)

	// Run the umbrella's init in the user's namespace, as the portable
	// Clojure runtimes do when they load the program: the AOT snapshot
	// keeps the refers and aliases it made, but not its runtime state.
	if lang.FindNamespace(lang.NewSymbol("YS-MAIN-UMBRELLA")) != nil {
		glj.Var("YS-MAIN-UMBRELLA", "init").Invoke()
	}

	args := os.Args[1:]
	anyArgs := make([]any, len(args))
	for i, arg := range args {
		anyArgs[i] = arg
	}

	// The YS globals exist only when the program links the YS runtime.
	if lang.FindNamespace(lang.NewSymbol("yamlscript.global")) != nil {
		// ENV: map of all environment variables
		environ := os.Environ()
		envPairs := make([]any, 0, len(environ)*2)
		for _, e := range environ {
			if idx := strings.IndexByte(e, '='); idx >= 0 {
				envPairs = append(envPairs, e[:idx], e[idx+1:])
			}
		}
		envVar := glj.Var("yamlscript.global", "ENV")
		alterVarRoot.Invoke(envVar, constantly.Invoke(lang.NewMap(envPairs...)))

		// CWD: current working directory
		cwd, _ := os.Getwd()
		cwdVar := glj.Var("yamlscript.global", "CWD")
		alterVarRoot.Invoke(cwdVar, constantly.Invoke(cwd))

		// RUN: runtime metadata map (includes args and pid)
		argsVec := lang.NewVector(anyArgs...)
		runMap := lang.NewMap(
			lang.NewKeyword("args"), argsVec,
			lang.NewKeyword("pid"), int64(os.Getpid()),
		)
		runVar := glj.Var("yamlscript.global", "RUN")
		alterVarRoot.Invoke(runVar, constantly.Invoke(runMap))
	}
	// NS: the user's namespace object, in every linked ys.vN umbrella
	for _, umbrella := range []string{YS-UMBRELLAS} {
		if lang.FindNamespace(lang.NewSymbol(umbrella)) != nil {
			nsVar := glj.Var(umbrella, "NS")
			alterVarRoot.Invoke(nsVar, constantly.Invoke(nsObj))
		}
	}

	// Load dependencies requested by portable use forms.
PORTABLE-USE-LOADS

	// ARGV and ARGS are set in -main function itself
	// Call -main with args
	myMain := glj.Var("NAMESPACE", "-main")
	myMain.Invoke(anyArgs...)
}
