--燐廻の三弦猫
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：对方主要阶段才能发动。用包含这张卡的自己场上的怪兽为素材进行同调召唤。
-- ②：这张卡在墓地存在的场合，以自己墓地1只其他的同调怪兽为对象才能发动。那只怪兽回到额外卡组，这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
local s,id,o=GetID()
-- 初始化卡片效果：设置同调召唤手续与苏生限制，并注册①对方主要阶段加速同调的诱发即时效果与②墓地回额外卡组苏生自身的起动效果
function s.initial_effect(c)
	-- 调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：对方主要阶段才能发动。用包含这张卡的自己场上的怪兽为素材进行同调召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.sccon)
	e1:SetTarget(s.sctarg)
	e1:SetOperation(s.scop)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合，以自己墓地1只其他的同调怪兽为对象才能发动。那只怪兽回到额外卡组，这张卡特殊召唤。（真实缺陷：e2:SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON，漏掉了返回额外卡组的 CATEGORY_TOEXTRA，详见第71行）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 效果①的发动条件函数：仅在对方回合的主要阶段1或主要阶段2才能发动
function s.sccon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认当前回合玩家不是效果控制者 tp（即对方回合）
	return Duel.GetTurnPlayer()~=tp
		-- 确认当前处于主要阶段1或主要阶段2
		and (Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2)
end
-- 效果①的目标函数：检查额外卡组是否存在可用这张卡作为素材进行同调召唤的怪兽，并登记额外卡组特殊召唤的操作信息
function s.sctarg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动条件检查：确认额外卡组存在至少1只可用这张卡作为素材进行同调召唤的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsSynchroSummonable,tp,LOCATION_EXTRA,0,1,nil,c) end
	-- 设置操作信息：预计从额外卡组特殊召唤1只怪兽到己方场上
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果①的处理函数：确认这张卡在己方场上表侧表示且仍与效果相关后，从额外卡组选择1只可同调召唤的怪兽并用包含这张卡的素材进行同调召唤
function s.scop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsControler(1-tp) or not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	-- 获取额外卡组中全部可用这张卡 c 作为素材进行同调召唤的怪兽组
	local g=Duel.GetMatchingGroup(Card.IsSynchroSummonable,tp,LOCATION_EXTRA,0,nil,c)
	if g:GetCount()>0 then
		-- 向己方玩家发送选择要特殊召唤的卡的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 以这张卡 c 为素材之一，对选中的同调怪兽执行同调召唤手续
		Duel.SynchroSummon(tp,sg:GetFirst(),c)
	end
end
-- 过滤条件：检查墓地目标是否为可以返回额外卡组的同调怪兽
function s.toefilter(c)
	return c:IsType(TYPE_SYNCHRO) and c:IsAbleToExtra()
end
-- 效果②的目标函数：检查己方怪兽区有空位、自身可特殊召唤且墓地存在其他可回额外卡组的同调怪兽作为对象
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.toefilter(chkc) end
	-- 发动条件检查：确认己方主要怪兽区仍有至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 确认己方墓地除自身 c 以外存在至少1只可作为对象的同调怪兽
		and Duel.IsExistingTarget(s.toefilter,tp,LOCATION_GRAVE,0,1,c) end
	-- 向己方玩家发送选择要返回卡组的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 选择己方墓地1只除自身以外的符合条件的同调怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.toefilter,tp,LOCATION_GRAVE,0,1,1,c)
	-- 设置操作信息：预计将目标怪兽 g 返回额外卡组（CATEGORY_TOEXTRA）
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,g,1,0,0)
	-- 设置操作信息：预计将墓地的这张卡自身 c 特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 效果②的处理函数：将目标同调怪兽返回额外卡组，若成功返回额外卡组且条件仍满足则特殊召唤自身并赋予离场除外效果
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选定的墓地同调怪兽对象
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	-- 【真实缺陷 / YGO402】Operation 调用 Duel.SendtoDeck 将墓地同调怪兽送回额外卡组，但效果 e2 的 SetCategory 仅声明了 CATEGORY_SPECIAL_SUMMON，遗漏了返回额外卡组的分类。按 ygopro-scripts 规范并结合第64行 SetOperationInfo，此处应补充 CATEGORY_TOEXTRA（而非诊断字面提示的 CATEGORY_TODECK），即改为 e2:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON)
	if Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0
		and tc:IsLocation(LOCATION_EXTRA)
		-- 确认此时己方场上仍有可用的主要怪兽区空格
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and c:IsRelateToEffect(e) then
		-- 将墓地的这张卡以表侧表示特殊召唤到己方场上，并判断是否特殊召唤成功
		if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
			-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
			e1:SetValue(LOCATION_REMOVED)
			c:RegisterEffect(e1,true)
		end
	end
end
