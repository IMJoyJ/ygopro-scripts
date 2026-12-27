--ヴァイロン・エレメント
-- 效果：
-- 自己场上表侧表示存在的名字带有「大日」的装备卡被破坏时，可以从自己卡组把最多和破坏数量相同数量的名字带有「大日」的调整在自己场上特殊召唤。把这个效果特殊召唤的怪兽作为同调素材的场合，不是名字带有「大日」的怪兽的同调召唤不能使用。
function c92035412.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 自己场上表侧表示存在的名字带有「大日」的装备卡被破坏时，可以从自己卡组把最多和破坏数量相同数量的名字带有「大日」的调整在自己场上特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(92035412,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCondition(c92035412.spcon)
	e2:SetTarget(c92035412.sptg)
	e2:SetOperation(c92035412.spop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选此前由自己控制、位于魔陷区表侧表示、属于「大日」字段且在场上类型为装备卡的被破坏卡片。
function c92035412.cfilter(c,tp)
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_SZONE) and c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousSetCard(0x30)
		and bit.band(c:GetPreviousTypeOnField(),TYPE_EQUIP)~=0
end
-- 发动条件：统计事件组 eg 中满足 cfilter 条件的被破坏「大日」装备卡数量并存入效果标签 Label，数量大于0时可发动。
function c92035412.spcon(e,tp,eg,ep,ev,re,r,rp)
	local ct=eg:FilterCount(c92035412.cfilter,nil,tp)
	e:SetLabel(ct)
	return ct>0
end
-- 过滤函数：筛选卡组中可以正常特殊召唤的「大日」调整怪兽。
function c92035412.spfilter(c,e,tp)
	return c:IsSetCard(0x30) and c:IsType(TYPE_TUNER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 目标函数：确认本卡不处于正在发动连锁的状态、自己怪兽区有空位且卡组存在至少1只符合条件的「大日」调整，并登记特殊召唤操作信息。
function c92035412.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsStatus(STATUS_CHAINING)
		-- 检查自己怪兽区是否有至少1个可用空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并且检查自己卡组中是否存在至少1只满足 spfilter 条件的「大日」调整怪兽。
		and Duel.IsExistingMatchingCard(c92035412.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己卡组特殊召唤至少1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果处理函数：按可用空位与破坏数量的较小值从卡组选择1至 ft 只「大日」调整怪兽特殊召唤，并赋予同调素材限制（缺陷：未检查青眼精灵龙效果 59822133）。
function c92035412.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区当前可用空位数量 ft（缺陷：未检查青眼精灵龙限制并缩减 ft=1）。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	if ft>e:GetLabel() then ft=e:GetLabel() end
	-- 向自己发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己卡组选择 1 至 ft 只满足 spfilter 条件的「大日」调整怪兽。
	local g=Duel.SelectMatchingCard(tp,c92035412.spfilter,tp,LOCATION_DECK,0,1,ft,nil,e,tp)
	local tc=g:GetFirst()
	-- 【脚本缺陷/YGO383】循环逐只 SpecialSummonStep 时未检查青眼精灵龙（59822133）的“不能同时特殊召唤2只以上怪兽”效果（Duel.IsPlayerAffectedByEffect(tp,59822133)）。按官方 FAQ fid=18176/24150，本卡属于上限可缩减型（1至ft），精灵龙适用时仍可发动但必须将可特召上限 ft 限制为 1，否则会违规同时特召多只怪兽。应在确定 ft 后补充 if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end。
	while tc do
		-- 将当前循环到的「大日」调整以表侧表示分步特殊召唤（SpecialSummonStep）到自己场上。
		Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
		-- 把这个效果特殊召唤的怪兽作为同调素材的场合，不是名字带有「大日」的怪兽的同调召唤不能使用。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
		e1:SetValue(c92035412.synlimit)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		tc=g:GetNext()
	end
	-- 完成分步特殊召唤的统一结算处理（Duel.SpecialSummonComplete）。
	Duel.SpecialSummonComplete()
end
-- 同调素材限制判断函数：若目标同调怪兽 c 不是「大日」怪兽则返回 true（禁止作为其同调素材）。
function c92035412.synlimit(e,c)
	if not c then return false end
	return not c:IsSetCard(0x30)
end
