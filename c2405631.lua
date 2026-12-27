--ゴーティスの死棘グオグリム
-- 效果：
-- 鱼族调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡和对方怪兽进行战斗的伤害步骤开始时才能发动。那只对方怪兽除外。
-- ②：对方准备阶段才能发动。这张卡除外。那之后，若作为这张卡的同调召唤的素材用过的一组怪兽在自己墓地齐集，可以把那一组特殊召唤。这个效果特殊召唤的怪兽从场上离开的场合除外。
local s,id,o=GetID()
-- 初始化卡片「魊影的死棘 古奥格利姆」：启用苏生限制与同调召唤手续（鱼族调整＋调整以外的怪兽1只以上），并注册①战斗伤害步骤开始时除外对方怪兽与②对方准备阶段自身除外并追招同调素材组的两个1回合各1次的诱发选发效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加同调召唤手续：1只鱼族调整（FilterBoolFunction(Card.IsRace,RACE_FISH)）＋调整以外的怪兽1只以上（NonTuner(nil),1），对应卡文「鱼族调整＋调整以外的怪兽1只以上」。
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_FISH),aux.NonTuner(nil),1)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡和对方怪兽进行战斗的伤害步骤开始时才能发动。那只对方怪兽除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_START)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：对方准备阶段才能发动。这张卡除外。那之后，若作为这张卡的同调召唤的素材用过的一组怪兽在自己墓地齐集，可以把那一组特殊召唤。（注：spop第61行存在YGO123警告，GetSummonType()==SUMMON_TYPE_SYNCHRO精确相等判定在带低位SUMMON_VALUE_*标记时会漏判）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- ①效果的发动检查与信息登记：确认战斗对象存在、属于对方控制且可以被除外，随后登记对该怪兽的除外操作信息（CATEGORY_REMOVE）。
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetHandler():GetBattleTarget()
	if chk==0 then return tc and tc:IsControler(1-tp) and tc:IsAbleToRemove() end
	-- 登记对战斗对象怪兽tc的除外操作信息（CATEGORY_REMOVE）。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,tc,1,0,0)
end
-- ①效果处理：重新取得当前战斗对象，若该怪兽仍与此次战斗关联，则将其表侧表示除外。
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetBattleTarget()
	if tc and tc:IsRelateToBattle() then
		-- 将与这张卡战斗的对方怪兽以效果原因（REASON_EFFECT）表侧表示（POS_FACEUP）除外。
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
-- ②效果发动条件：仅在对方的回合（Duel.GetTurnPlayer()==1-tp）的准备阶段满足发动条件。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为对方（1-tp）。
	return Duel.GetTurnPlayer()==1-tp
end
-- ②效果的发动检查与信息登记：确认这张卡自身可以被除外，并登记除外自身的操作信息（CATEGORY_REMOVE）。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemove() end
	-- 登记对自身c的除外操作信息（CATEGORY_REMOVE）。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,c,1,0,0)
end
-- 同调素材复原过滤函数：确认素材卡现在仍在自己墓地、原因同时包含REASON_SYNCHRO与REASON_MATERIAL（0x80008）、原因卡是这张卡自身，且可以被玩家tp正常特殊召唤。
function s.mgfilter(c,e,tp,sync)
	return c:IsControler(tp) and c:IsLocation(LOCATION_GRAVE)
		and (c:GetReason()&0x80008)==0x80008 and c:GetReasonCard()==sync
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果处理：若自身仍关联则记录同调素材组mg并执行除外；若成功除外且在除外区、属于同调召唤（注：第61行GetSummonType()==SUMMON_TYPE_SYNCHRO存在YGO123警告，宜改用IsSummonType）、素材数大于0、不违反青眼精灵龙同时特招限制、空位充足且全组素材仍在自己墓地不受王家长眠之谷阻碍，则玩家可选择在BreakEffect后将整组素材特殊召唤并赋予离场除外效果。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local mg=c:GetMaterial()
	local ct=#mg
	-- 【真缺陷/健壮性警告/YGO123】第61行使用了c:GetSummonType()==SUMMON_TYPE_SYNCHRO精确相等判定。据ocgcore（libcard.cpp:882-887、1340-1346、card.h:427-440、operations.cpp:4990），刚除外时summon_info保留DEFAULT_SUMMON_TYPE（含低16位SUMMON_VALUE_CUSTOM_TYPE），常规同调召唤可正常通过，但若该卡经由附加低位SUMMON_VALUE_*自定义标记的效果被「当作同调召唤作特殊召唤」，精确相等会因低位不等而漏判为false；建议改用无子类型重叠风险的c:IsSummonType(SUMMON_TYPE_SYNCHRO)。
	if Duel.Remove(c,POS_FACEUP,REASON_EFFECT)>0 and c:IsLocation(LOCATION_REMOVED) and c:GetSummonType()==SUMMON_TYPE_SYNCHRO
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and ct>0 and (ct==1 or not Duel.IsPlayerAffectedByEffect(tp,59822133)) and ct<=Duel.GetLocationCount(tp,LOCATION_MZONE)
		-- 检查整组同调素材mg是否全部符合s.mgfilter且不受王家长眠之谷（NecroValleyFilter）阻碍；若全部齐集，则询问玩家tp是否把该组同调素材怪兽特殊召唤。
		and mg:FilterCount(aux.NecroValleyFilter(s.mgfilter),nil,e,tp,c)==ct and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否把同调素材怪兽特殊召唤？"
		-- 插入BreakEffect中断当前效果时点，使「这张卡除外」与「特殊召唤同调素材组」视为不同时处理（符合官方FAQ裁定）。
		Duel.BreakEffect()
		-- 遍历同调素材组mg中的每一只怪兽tc。
		for tc in aux.Next(mg) do
			-- 使用SpecialSummonStep逐只将同调素材怪兽以表侧表示特殊召唤到tp场上。
			if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
				-- 这个效果特殊召唤的怪兽从场上离开的场合除外。
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetValue(LOCATION_REMOVED)
				e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
				tc:RegisterEffect(e1,true)
			end
		end
		-- 调用SpecialSummonComplete完成本组所有同调素材怪兽的同时特殊召唤结算。
		Duel.SpecialSummonComplete()
	end
end
