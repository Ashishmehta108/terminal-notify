#!/usr/bin/env node

const { exec } = require('child_process');
const path = require('path');
const fs = require('fs');
const os = require('os');

function playSound(mp3Path, callback) {
  if (!fs.existsSync(mp3Path)) {
    console.error(`[terminal-notify] ERROR: MP3 file not found: ${mp3Path}`);
    if (callback) callback(new Error('File not found'));
    return;
  }

  const absolutePath = path.resolve(mp3Path).replace(/\//g, '\\');
  
  // Create temporary VBScript file
  const tempVBS = path.join(os.tmpdir(), `play_sound_${Date.now()}.vbs`);
  
  const vbscript = `
Set player = CreateObject("WMPlayer.OCX")
player.settings.volume = 100
player.URL = "${absolutePath}"
player.controls.play

' Wait for media to load
While player.playState = 9
  WScript.Sleep 100
Wend

' Wait for playback to complete
While player.playState <> 1
  WScript.Sleep 100
Wend

' Cleanup
player.close
Set player = Nothing

' Delete this script
Set fso = CreateObject("Scripting.FileSystemObject")
fso.DeleteFile WScript.ScriptFullName
  `.trim();

  try {
    fs.writeFileSync(tempVBS, vbscript, 'utf8');
    
    // Execute VBScript in background (returns immediately)
    exec(`wscript.exe //Nologo "${tempVBS}"`, {
      windowsHide: true,
      detached: true,
      stdio: 'ignore'
    });
    
    if (callback) callback(null);
  } catch (error) {
    console.error('[terminal-notify] ERROR: Failed to create/execute VBScript');
    if (callback) callback(error);
  }
}

// CLI entry point
if (require.main === module) {
  const args = process.argv.slice(2);
  
  if (args.length === 0) {
    const defaultSound = path.join(__dirname, 'sounds', 'notification.mp3');
    playSound(defaultSound);
    console.log('[terminal-notify] 🔔 Sound playing in background...');
  } else if (args[0] === '--help' || args[0] === '-h') {
    console.log(`
Usage: node playSound.js [path/to/sound.mp3]

Options:
  --help, -h    Show this help message
  --test        Test with default notification sound

Examples:
  node playSound.js
  node playSound.js C:\\custom\\sound.mp3
    `);
  } else if (args[0] === '--test') {
    const defaultSound = path.join(__dirname, 'sounds', 'notification.mp3');
    console.log('[terminal-notify] Testing background sound playback...');
    playSound(defaultSound);
    console.log('[terminal-notify] 🔔 Sound started in background!');
  } else {
    playSound(args[0]);
  }
}

module.exports = { playSound };