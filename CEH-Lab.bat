@echo off
REM Avvia la GUI del CEHv13 Lab Manager (doppio clic).
powershell -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0lab-gui.ps1"
