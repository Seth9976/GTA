#pragma once

void ScriptMain();
void set_status_text(std::string str, DWORD time = 2500, bool isGxtEntry = false);

extern bool doNetshopRepl;
extern bool doNetshopRepl2;
extern bool doNetshopRepl3;