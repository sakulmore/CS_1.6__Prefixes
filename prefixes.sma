#include <amxmodx>
#include <amxmisc>

#define PLUGIN_NAME     "Prefixes"
#define PLUGIN_VERSION  "1.0"
#define PLUGIN_AUTHOR   "sakulmore"

new g_szCfgFile[128]
new Array:g_aPrefixes

enum _:PrefixData {
    pd_szPrefix[32],
    pd_iFlags,
    pd_iPrefixColor,
    pd_iChatColor
}

public plugin_init() {
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, PLUGIN_AUTHOR)
    
    register_clcmd("say", "Cmd_Say")
    register_clcmd("say_team", "Cmd_SayTeam")
    
    LoadConfig()
}

public plugin_end() {
    if (g_aPrefixes) {
        ArrayDestroy(g_aPrefixes)
    }
}

LoadConfig() {
    g_aPrefixes = ArrayCreate(PrefixData)
    
    new szDataDir[128]
    get_localinfo("amxx_datadir", szDataDir, charsmax(szDataDir))
    formatex(g_szCfgFile, charsmax(g_szCfgFile), "%s/chat_prefixes.cfg", szDataDir)
    
    if (!file_exists(g_szCfgFile)) {
        new file = fopen(g_szCfgFile, "wt")
        if (file) {
            fprintf(file, "; Chat Prefixes - Config File%c", 10)
            fprintf(file, ";%c", 10)
            fprintf(file, "; Syntax:%c", 10)
            fprintf(file, "; %c<prefix>%c %c<admin_flags>%c %c<prefix_color>%c %c<chat_color>%c%c", 34, 34, 34, 34, 34, 34, 34, 34, 10)
            fprintf(file, ";%c", 10)
            fprintf(file, "; Available colors for: %c<prefix_color>%c and %c<chat_color>%c%c", 34, 34, 34, 34, 10)
            fprintf(file, "; green = Green Color%c", 10)
            fprintf(file, "; team = Team Color%c", 10)
            fprintf(file, "; default = Default (yellow) Color%c", 10)
            fprintf(file, ";%c", 10)
            
            fprintf(file, "%c[Admin]%c %cm%c %cteam%c %cteam%c%c", 34, 34, 34, 34, 34, 34, 34, 34, 10)
            fprintf(file, "%c[Player]%c %cz%c %cgreen%c %cdefault%c%c", 34, 34, 34, 34, 34, 34, 34, 34, 10)

            fclose(file)
        }
    }
    
    new file = fopen(g_szCfgFile, "rt")
    if (!file) return
    
    new szLine[256], szPrefix[32], szFlags[32], szPColor[16], szCColor[16]
    new data[PrefixData]
    
    while (!feof(file)) {
        fgets(file, szLine, charsmax(szLine))
        trim(szLine)
        
        if (!szLine[0] || szLine[0] == ';') continue
        
        parse(szLine, szPrefix, charsmax(szPrefix), szFlags, charsmax(szFlags), szPColor, charsmax(szPColor), szCColor, charsmax(szCColor))
        
        copy(data[pd_szPrefix], 31, szPrefix)
        data[pd_iFlags] = read_flags(szFlags)
        data[pd_iPrefixColor] = GetColorCode(szPColor)
        data[pd_iChatColor] = GetColorCode(szCColor)
        
        ArrayPushArray(g_aPrefixes, data)
    }
    fclose(file)
}

GetColorCode(const szColor[]) {
    if (equal(szColor, "green")) return 4
    if (equal(szColor, "team")) return 3
    return 1
}

public Cmd_Say(id) {
    return HandleSay(id, 0)
}

public Cmd_SayTeam(id) {
    return HandleSay(id, 1)
}

HandleSay(id, isTeam) {
    new szArgs[192]
    read_args(szArgs, charsmax(szArgs))
    remove_quotes(szArgs)
    
    if (!szArgs[0]) {
        return PLUGIN_CONTINUE
    }
    
    new data[PrefixData]
    new bool:bMatch = false
    new iSize = ArraySize(g_aPrefixes)
    new iFlags = get_user_flags(id)
    
    for (new i = 0; i < iSize; i++) {
        ArrayGetArray(g_aPrefixes, i, data)
        
        if (iFlags & data[pd_iFlags]) {
            bMatch = true
            break
        }
    }
    
    if (!bMatch) return PLUGIN_CONTINUE
    
    new szName[32]
    get_user_name(id, szName, charsmax(szName))
    
    new isAlive = is_user_alive(id)
    new team = get_user_team(id)
    
    new szFormatted[256], len = 0
    
    len += formatex(szFormatted[len], charsmax(szFormatted)-len, "%c", 1)
    
    if (!isAlive) {
        if (team == 3) len += formatex(szFormatted[len], charsmax(szFormatted)-len, "*SPEC* ")
        else len += formatex(szFormatted[len], charsmax(szFormatted)-len, "*DEAD* ")
    }
    
    if (isTeam) {
        if (team == 1) len += formatex(szFormatted[len], charsmax(szFormatted)-len, "(Terrorist) ")
        else if (team == 2) len += formatex(szFormatted[len], charsmax(szFormatted)-len, "(Counter-Terrorist) ")
        else if (team == 3) len += formatex(szFormatted[len], charsmax(szFormatted)-len, "(Spectator) ")
    }
    
    len += formatex(szFormatted[len], charsmax(szFormatted)-len, "%c%s ", data[pd_iPrefixColor], data[pd_szPrefix])
    
    len += formatex(szFormatted[len], charsmax(szFormatted)-len, "%c%s %c: ", 3, szName, 1)
    
    len += formatex(szFormatted[len], charsmax(szFormatted)-len, "%c%s", data[pd_iChatColor], szArgs)
    
    new players[32], pnum, target
    get_players(players, pnum, "ch")
    
    for (new i = 0; i < pnum; i++) {
        target = players[i]
        
        if (isTeam && get_user_team(target) != team) continue
        
        if (!isAlive && is_user_alive(target)) continue
        
        message_begin(MSG_ONE, get_user_msgid("SayText"), _, target)
        write_byte(id)
        write_string(szFormatted)
        message_end()
    }
    
    return PLUGIN_HANDLED
}