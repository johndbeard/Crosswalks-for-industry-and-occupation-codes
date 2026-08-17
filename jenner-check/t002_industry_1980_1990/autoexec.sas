/* cap input rows for the captured run */
options obs=100;

/* the original script writes to a libref named USER pointed at C:\Desktop\Data;
   Jenner's default WORK library plays that role here since the bundle carries
   its own inline sample data rather than reading from disk. */
libname USER "%sysfunc(pathname(work))";
