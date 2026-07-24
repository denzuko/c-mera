(include <stdio.h>)

(function main () -> int
  (printf "%s\\n" "x\" injected(); //")
  (return 0))

;;## x" injected(); //
