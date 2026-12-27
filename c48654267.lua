--覇王龍ズァーク－シンクロ・ユニバース
-- 效果：
-- ←1 【灵摆】 1→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：把自己场上1只「霸王眷龙」灵摆怪兽或「霸王门」灵摆怪兽解放才能发动。这张卡特殊召唤。
-- 【怪兽效果】
-- 调整＋调整以外的暗属性灵摆怪兽1只以上
-- ①：这张卡只要在怪兽区域存在，卡名当作「霸王龙 扎克」使用。
-- ②：这张卡战斗破坏对方怪兽的伤害计算后或者给与对方战斗伤害时才能发动。从自己的卡组·额外卡组·墓地把最多2只「霸王眷龙」怪兽守备表示特殊召唤。
-- ③：怪兽区域的这张卡被战斗·效果破坏的场合才能发动。这张卡在自己的灵摆区域放置。
function c48654267.initial_effect(c)
	-- 登记这张卡的卡文记载了「霸王龙 扎克」(13331639)的卡名
	aux.AddCodeList(c,13331639)
	-- ①：这张卡只要在怪兽区域存在，卡名当作「霸王龙 扎克」(13331639)使用
	aux.EnableChangeCode(c,13331639,LOCATION_MZONE)
	-- 为这张卡注册灵摆怪兽属性（灵摆召唤及灵摆卡的发动）
	aux.EnablePendulumAttribute(c)
	c:EnableReviveLimit()
	-- 指定同调召唤素材：调整＋调整以外的暗属性灵摆怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(c48654267.matfilter),1)
	-- 这个卡名的灵摆效果1回合只能使用1次。①：把自己场上1只「霸王眷龙」灵摆怪兽或「霸王门」灵摆怪兽解放才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(48654267,0))  --"从灵摆区域特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,48654267)
	e1:SetCost(c48654267.pspcost)
	e1:SetTarget(c48654267.psptg)
	e1:SetOperation(c48654267.pspop)
	c:RegisterEffect(e1)
	-- ②：这张卡战斗破坏对方怪兽的伤害计算后或者给与对方战斗伤害时才能发动。从自己的卡组·额外卡组·墓地把最多2只「霸王眷龙」怪兽守备表示特殊召唤。【真实缺陷/YGO316】：此效果误写了 e2:SetCategory(CATEGORY_POSITION)（漏标 CATEGORY_SPECIAL_SUMMON）且误加了 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)（本效果不取对象）。实际影响：会漏检响应 CATEGORY_SPECIAL_SUMMON 的效果，并使不取对象的效果被当成取对象效果处理。正确思路：将 SetCategory 改为 CATEGORY_SPECIAL_SUMMON，并移除 EFFECT_FLAG_CARD_TARGET。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(48654267,1))  --"特殊召唤「霸王眷龙」怪兽"
	e2:SetCategory(CATEGORY_POSITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLED)
	e2:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e2:SetCondition(c48654267.spcon1)
	e2:SetTarget(c48654267.sptg)
	e2:SetOperation(c48654267.spop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_BATTLE_DAMAGE)
	e3:SetCondition(c48654267.spcon2)
	c:RegisterEffect(e3)
	-- ③：怪兽区域的这张卡被战斗·效果破坏的场合才能发动。这张卡在自己的灵摆区域放置。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(48654267,2))  --"在灵摆区域放置"
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DESTROYED)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCondition(c48654267.pencon)
	e4:SetTarget(c48654267.pentg)
	e4:SetOperation(c48654267.penop)
	c:RegisterEffect(e4)
end
-- 非调整同调素材过滤器：筛选暗属性灵摆怪兽
function c48654267.matfilter(c)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_PENDULUM)
end
-- 解放代价过滤器：筛选自己场上解放后能腾出怪兽区格子的「霸王眷龙」或「霸王门」灵摆怪兽
function c48654267.cfilter(c,tp)
	-- 判断卡是否为「霸王门」(0x10f8)或「霸王眷龙」(0x20f8)灵摆怪兽，且解放它后自己场上仍有可用怪兽区
	return c:IsSetCard(0x10f8,0x20f8) and c:IsType(TYPE_PENDULUM) and Duel.GetMZoneCount(tp,c)>0
		and (c:IsFaceup() or c:IsControler(tp))
end
-- 灵摆效果①的代价函数：选择并解放1只符合条件的「霸王眷龙」或「霸王门」灵摆怪兽
function c48654267.pspcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件：自己场上是否存在至少1只符合解放条件的「霸王眷龙」或「霸王门」灵摆怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,c48654267.cfilter,1,nil,tp) end
	-- 向操作玩家发出选择要解放的卡的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 让玩家从可解放的卡中选择1只符合 cfilter 条件的怪兽
	local g=Duel.SelectReleaseGroup(tp,c48654267.cfilter,1,1,nil,tp)
	-- 将选中的怪兽作为发动代价解放
	Duel.Release(g,REASON_COST)
end
-- 灵摆效果①的目标函数：检查自身是否可以特殊召唤并设置操作信息
function c48654267.psptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：将自身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 灵摆效果①的处理函数：若自身仍与效果关联则特殊召唤到自己场上
function c48654267.pspop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将自身表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 怪兽效果②的战破触发条件：自身未被战斗破坏且战斗对象已被战斗破坏
function c48654267.spcon1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and bc~=nil and bc:IsStatus(STATUS_BATTLE_DESTROYED)
end
-- 怪兽效果②的战伤触发条件：自身未被战斗破坏且受到战斗伤害的玩家不是自己
function c48654267.spcon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and ep~=tp
end
-- 特殊召唤过滤器：筛选卡组·额外卡组·墓地中可守备表示特殊召唤到对应可用区域的「霸王眷龙」怪兽
function c48654267.spfilter(c,e,tp)
	return c:IsSetCard(0x20f8) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
		-- 若怪兽位于卡组或墓地，需自己主要怪兽区有可用空格
		and (c:IsLocation(LOCATION_DECK+LOCATION_GRAVE) and Duel.GetMZoneCount(tp)>0
			-- 若怪兽位于额外卡组，需额外怪兽区或连接区有可用于该怪兽的空格
			or c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
end
-- 怪兽效果②的目标函数：检查是否存在可特殊召唤的「霸王眷龙」怪兽并设置操作信息。【真实缺陷/YGO316】：此处声明了 CATEGORY_SPECIAL_SUMMON，但 e2:SetCategory 误写为 CATEGORY_POSITION 未包含 CATEGORY_SPECIAL_SUMMON，应修正 e2 的 SetCategory。
function c48654267.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件：自己卡组·额外卡组·墓地是否存在至少1只符合 spfilter 条件的「霸王眷龙」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c48654267.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置操作信息：从自己卡组·额外卡组·墓地特殊召唤怪兽。【真实缺陷/YGO316】：对应效果 e2 的 SetCategory 写成了 CATEGORY_POSITION 而漏标 CATEGORY_SPECIAL_SUMMON，导致分类与操作信息不一致（影响依赖 SetCategory 检测特殊召唤的效果），应将 e2:SetCategory 改为 CATEGORY_SPECIAL_SUMMON。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE)
end
-- 判断卡是否位于额外卡组且为里侧的融合·同调·超量怪兽
function c48654267.exfilter2(c)
	return c:IsLocation(LOCATION_EXTRA) and c:IsFacedown() and c:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ)
end
-- 判断卡是否位于额外卡组且为连接怪兽或表侧的灵摆怪兽
function c48654267.exfilter3(c)
	return c:IsLocation(LOCATION_EXTRA) and (c:IsType(TYPE_LINK) or (c:IsFaceup() and c:IsType(TYPE_PENDULUM)))
end
-- 组合校验函数：确保所选卡组总数及各区域（卡组·墓地、额外里侧融合/同调/超量、额外连接/表侧灵摆、额外总数限制）均不超过可用上限
function c48654267.gcheck(g,ft1,ft2,ft3,ect,ft)
	return #g<=ft
		and g:FilterCount(Card.IsLocation,nil,LOCATION_DECK+LOCATION_GRAVE)<=ft1
		and g:FilterCount(c48654267.exfilter2,nil)<=ft2
		and g:FilterCount(c48654267.exfilter3,nil)<=ft3
		and g:FilterCount(Card.IsLocation,nil,LOCATION_EXTRA)<=ect
end
-- 怪兽效果②的处理函数：计算各区域可用格子数及青眼精灵龙/召唤之门限制，让玩家选1到2只「霸王眷龙」怪兽守备表示特殊召唤
function c48654267.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己主怪兽区的可用空格数
	local ft1=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 获取自己从额外卡组特殊召唤融合·同调·超量怪兽的可用空格数
	local ft2=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ)
	-- 获取自己从额外卡组特殊召唤灵摆·连接怪兽的可用空格数
	local ft3=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_PENDULUM+TYPE_LINK)
	-- 获取自己场上总共可用的怪兽区空格数
	local ft=Duel.GetUsableMZoneCount(tp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then
		if ft1>0 then ft1=1 end
		if ft2>0 then ft2=1 end
		if ft3>0 then ft3=1 end
		ft=1
	end
	-- 若受「召唤之门」(29724053)影响，则将本回合从额外卡组可特殊召唤的剩余次数作为上限
	local ect=(c29724053 and Duel.IsPlayerAffectedByEffect(tp,29724053) and c29724053[tp]) or ft
	local loc=0
	if ft1>0 then loc=loc+LOCATION_DECK+LOCATION_GRAVE end
	if ect>0 and (ft2>0 or ft3>0) then loc=loc+LOCATION_EXTRA end
	if loc==0 then return end
	-- 从符合位置条件的区域获取满足 spfilter 且受王家长眠之谷过滤的候选怪兽组
	local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c48654267.spfilter),tp,loc,0,nil,e,tp)
	if sg:GetCount()==0 then return end
	-- 向操作玩家发出选择要特殊召唤的卡的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local rg=sg:SelectSubGroup(tp,c48654267.gcheck,false,1,2,ft1,ft2,ft3,ect,ft)
	-- 将选中的「霸王眷龙」怪兽表侧守备表示特殊召唤到自己场上
	Duel.SpecialSummon(rg,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 怪兽效果③的发动条件：自身此前在怪兽区域且当前为表侧表示（被破坏后仍为表侧）
function c48654267.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
-- 怪兽效果③的目标函数：检查自己至少有一个灵摆区域可用
function c48654267.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己左右两个灵摆区域（序号0或1）是否至少有一个为空
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
-- 怪兽效果③的处理函数：若自身仍与效果关联则放置到自己的灵摆区域
function c48654267.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将自身表侧表示移动到自己的灵摆区域
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
