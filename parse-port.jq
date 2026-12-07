if type != "object" or .port != 8 or .cpssDxChPortManagerPortParamsGet != "GT_OK (0)" or .cpssDxChPortManagerStatusGet != "GT_OK (0)" then error("invalid status") else . end |
if .regPort.fecType != "CPSS_PORT_FEC_MODE_DISABLED_E (1)" then error("unsupported fec")
elif .regPort.ifMode == "CPSS_PORT_INTERFACE_MODE_1000BASE_X_E (6)" and .regPort.speed == "CPSS_PORT_SPEED_1000_E (2)" then {port:8,mode:6,speed:2,fec:1}
elif .regPort.ifMode == "CPSS_PORT_INTERFACE_MODE_2500BASE_X_E (55)" and .regPort.speed == "CPSS_PORT_SPEED_2500_E (5)" then {port:8,mode:55,speed:5,fec:1}
else error("unsupported mode or speed") end
