// the TrapScript extension's one command: run the current .trap file with the installed trapscript.
// everything else (colouring, comments, brackets, snippets, the file icon) is declared in
// package.json and needs no code
const vscode = require('vscode');
const fs = require('fs');
const path = require('path');

const TERMINAL_NAME = 'TrapScript';

function activate(context) {
  context.subscriptions.push(
    vscode.commands.registerCommand('trapscript.run', async (uri) => {
      const document = uri
        ? await vscode.workspace.openTextDocument(uri)
        : vscode.window.activeTextEditor && vscode.window.activeTextEditor.document;
      if (!document || document.languageId !== 'trapscript') {
        vscode.window.showErrorMessage('Open a .trap file to run it.');
        return;
      }
      if (document.isUntitled) {
        vscode.window.showErrorMessage('Save the file as a .trap file first.');
        return;
      }
      await document.save();

      const setting = vscode.workspace.getConfiguration('trapscript').get('path') || 'trapscript';
      const trapscript = resolve(setting);
      if (!trapscript) {
        vscode.window.showErrorMessage(
          `Can't find "${setting}". Install TrapScript, or set trapscript.path to the full path of trapscript.exe.`
        );
        return;
      }

      // trapscript runs as the terminal's own process, so no shell has to quote the paths, and a
      // program that reads input with spill can be typed into. the old run's terminal goes first
      for (const terminal of vscode.window.terminals) {
        if (terminal.name === TERMINAL_NAME) terminal.dispose();
      }
      const terminal = vscode.window.createTerminal({
        name: TERMINAL_NAME,
        shellPath: trapscript,
        shellArgs: [document.fileName],
        cwd: path.dirname(document.fileName),
      });
      terminal.show();
    })
  );
}

// the setting as a file that exists: an absolute or relative path as given, or a bare name
// looked up on PATH the way a shell would, with Windows' extensions
function resolve(command) {
  if (command.includes('/') || command.includes('\\')) {
    return fs.existsSync(command) ? command : null;
  }
  const extensions =
    process.platform === 'win32' ? (process.env.PATHEXT || '.EXE').split(';').concat(['']) : [''];
  for (const dir of (process.env.PATH || '').split(path.delimiter)) {
    if (!dir) continue;
    for (const ext of extensions) {
      const candidate = path.join(dir, command + ext.toLowerCase());
      if (fs.existsSync(candidate) && fs.statSync(candidate).isFile()) return candidate;
    }
  }
  return null;
}

function deactivate() {}

module.exports = { activate, deactivate };
