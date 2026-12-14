## This run: the Brassmoor port venues and the workshop

1. brassmoor_docks (216x264): the docks. Ideas, your call: the crane hook swaying a hair, the berth
   number sign blinking, work lights, a welding flicker on the tug, a cargo lamp. Leave the space seen
   through the big arch alone: real ships passing through it will be added by code, not by you.
2. brassmoor_freight (216x264): the freight exchange (a ticker board, belts, lamps...). Your call.
3. workshop (workshop_lit.png 216x104, plus workshop_dark.png for the unpowered room). The fan is
   already there (workshop/fan.txt, props.json): keep it as is. Add what the room wants: e.g. a lamp,
   a gauge, a readout, all with "when": {"powered": true}; optionally something faint in the dark
   (a single standby LED) with {"powered": false}.
