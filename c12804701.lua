--アロマヒーリング
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：自己回复自己场上的「芳香」怪兽种类×1000基本分。
-- ②：把墓地的这张卡除外，以自己墓地1只「芳香」怪兽为对象才能发动。那只怪兽特殊召唤。那之后，自己回复500基本分。这个效果特殊召唤的怪兽从场上离开的场合除外。
local s,id,o=GetID()
-- 初始化卡片效果：注册①回复基本分效果 e1 与②墓地除外苏生并回复基本分效果 e2，两者共用 CountLimit(1,id) 实现同名卡1回合只能使用其中1个。
function s.initial_effect(c)
	-- ①：自己回复自己场上的「芳香」怪兽种类×1000基本分。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.rectg)
	e1:SetOperation(s.recop)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，以自己墓地1只「芳香」怪兽为对象才能发动。那只怪兽特殊召唤。那之后，自己回复500基本分。这个效果特殊召唤的怪兽从场上离开的场合除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1,id)
	-- 设置②效果的发动代价：把墓地的这张卡除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- ①效果过滤函数：筛选自己场上表侧表示的「芳香」（0xc9）怪兽。
function s.recfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xc9)
end
-- ①效果的目标/操作信息函数：检查是否存在「芳香」怪兽，按种类数（GetClassCount(Card.GetCode)）×1000 计算回复值并设置 CATEGORY_RECOVER 操作信息。
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否存在至少1只满足 s.recfilter 的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.recfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 获取自己怪兽区中所有表侧表示的「芳香」怪兽组 g。
	local g=Duel.GetMatchingGroup(s.recfilter,tp,LOCATION_MZONE,0,nil)
	local rec=g:GetClassCount(Card.GetCode)*1000
	-- 设置本次连锁的操作信息：CATEGORY_RECOVER，目标玩家 tp，回复数值 rec。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,rec)
end
-- ①效果结算函数：重新计算自己场上表侧「芳香」怪兽的种类数×1000，使自己回复该数值的基本分。
function s.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取结算时自己怪兽区中所有表侧表示的「芳香」怪兽组 g。
	local g=Duel.GetMatchingGroup(s.recfilter,tp,LOCATION_MZONE,0,nil)
	local rec=g:GetClassCount(Card.GetCode)*1000
	-- 以效果原因（REASON_EFFECT）使玩家 tp 回复 rec 基本分。
	Duel.Recover(tp,rec,REASON_EFFECT)
end
-- ②效果过滤函数：筛选能被本效果特殊召唤的「芳香」（0xc9）怪兽。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xc9) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的目标检查函数：确认存在可用怪兽格且墓地有满足 s.spfilter 的可取对象怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区是否有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只满足 s.spfilter 的可取对象怪兽。
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向操作玩家 tp 发送选择要特殊召唤怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家 tp 从自己墓地选择1只符合条件的「芳香」怪兽设为对象。
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置本次连锁的对象玩家为 tp。
	Duel.SetTargetPlayer(tp)
	-- 设置本次连锁的对象参数为 500（回复基本分数值）。
	Duel.SetTargetParam(500)
	-- 设置本次连锁的特殊召唤操作信息（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	-- 设置本次连锁的回复操作信息（CATEGORY_RECOVER，数值 500）。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,500)
end
-- ②效果结算函数：若对象怪兽仍与本效果保持联系，以 SpecialSummonStep 特殊召唤并附加离场除外效果，完成特召后中断效果（BreakEffect）并回复500基本分。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁的第1个对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	-- 从连锁信息中获取对象玩家 p 与对象参数 d（500）。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	if tc:IsRelateToEffect(e) then
		-- 尝试将对象怪兽 tc 以表侧表示特殊召唤到自己场上（分解步骤以便先注册离场除外效果）。
		if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
			-- 这个效果特殊召唤的怪兽从场上离开的场合除外。那之后，自己回复500基本分。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetValue(LOCATION_REMOVED)
			e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
			tc:RegisterEffect(e1,true)
			-- 完成分解的特殊召唤步骤并触发相关时点。
			Duel.SpecialSummonComplete()
			-- 调用 Duel.BreakEffect() 使后续回复基本分与特殊召唤视为不同时处理（对应卡文“那之后”）。
			Duel.BreakEffect()
			-- 【真实脚本缺陷·YGO402】发动型效果 e2 的结算会无条件调用 Duel.Recover(p,d,REASON_EFFECT)（且第57行已调用 Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,500)），但第19行 e2:SetCategory(CATEGORY_SPECIAL_SUMMON) 漏写了 +CATEGORY_RECOVER。这会导致依赖 HasCategory(CATEGORY_RECOVER) 的效果检测或 AI 判断漏识该效果的回复属性，应补充为 CATEGORY_SPECIAL_SUMMON+CATEGORY_RECOVER。
			Duel.Recover(p,d,REASON_EFFECT)
		end
	end
end
