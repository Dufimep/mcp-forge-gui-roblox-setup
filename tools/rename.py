import re,sys,pathlib
root=pathlib.Path('/home/user/guardian-rising/src')
M={
'Swords':'Guardians','swords':'guardians','sword':'guardian','Sword':'Guardian','SWORD':'GUARDIAN','SWORDS':'GUARDIANS',
'SwordAnim':'CharAnim','SwordIndex':'GuardianIndex','swordIndex':'guardianIndex','swordTier':'guardianTier','swordLevel':'awakenLevel','swordLevels':'awaken',
'swordMult':'guardianMult','swordCount':'guardianCount','swordId':'guardianId','swordReveal':'guardianReveal','nextSword':'nextGuardian','ownsSword':'ownsGuardian','ownSword':'ownGuardian',
'MainSwords':'MainGuardians','relicSwords':'relicGuardians','EquipSword':'EquipGuardian','BuySword':'BuyGuardian','UnequipSword':'UnequipGuardian',
'SwordUnlocked':'GuardianUnlocked','SwordEquipped':'GuardianEquipped','SwordLevel':'AwakenLevel','SwordDef':'GuardianDef','buildSwords':'buildGuardians','buildSword':'buildGuardian','clearSword':'clearGuardian','HeldSword':'GuardianModel','dropSword':'dropBlade',
'Forge':'Awaken','forge':'awakenUp','Forged':'Awakened','forged':'awakened','forgeCost':'awakenCost','ForgeArea':'AwakenArea','buildForge':'buildAwaken',
'Auras':'Beasts','auras':'beasts','aura':'beast','Aura':'Beast','AuraById':'BeastById','EquipAura':'EquipBeast','BuyAura':'BuyBeast','showAura':'showBeast','buildAuras':'buildBeasts','buildAura':'buildCloak','clearAura':'clearCloak','lastAura':'lastBeast',
'Pets':'Summons','pets':'summons','pet':'summon','Pet':'Summon','petId':'summonId','petValue':'summonValue','petMult':'summonMult','petSlots':'summonSlots','PetSlots':'SummonSlots','PetSpace':'SummonSpace','petCount':'summonCount','AddPet':'AddSummon','EquipPet':'EquipSummon','DeletePet':'DeleteSummon','rollPet':'rollSummon','nextPetId':'nextSummonId','showPets':'showSummons','buildPets':'buildFollowers','clearPets':'clearFollowers','lastPets':'lastSummons','pet_gem':'su_relic',
'Eggs':'Scrolls','eggs':'scrolls','egg':'scroll','Egg':'Scroll','eggId':'scrollId','EggById':'ScrollById','Egg_':'Scroll_','buildEgg':'buildScroll','eggstand':'scrollstand',
'Golden':'Gilded','golden':'gilded','GoldenMult':'GildedMult',
'power':'chi','Power':'Chi','POWER':'CHI','AddPower':'AddChi','powerEarned':'chiEarned','hpPerPower':'hpPerChi','nPower':'nChi',
'armory':'shrine','Armory':'Shrine',
'SwordspireUlt':'GuardianUlt','SwordspireShake':'GuardianShake','Swordspire_LB_':'GuardianRising_LB_',
'Spirits':'Summons','spirits':'summons',
}
pat=re.compile(r'[A-Za-z_][A-Za-z_]*')
for f in root.rglob('*.luau'):
    t=f.read_text()
    t=pat.sub(lambda m:M.get(m.group(0),m.group(0)),t)
    t=t.replace('Swordspire_Profiles_v1','GuardianRising_Profiles_v1').replace('SWORDSPIRE','GUARDIAN RISING')
    f.write_text(t)
d=root/'StarterPlayer/StarterPlayerScripts/Client'
if (d/'SwordAnim.luau').exists():(d/'SwordAnim.luau').rename(d/'CharAnim.luau')
