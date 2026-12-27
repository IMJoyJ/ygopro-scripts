--調獄神ジュノーラ
-- 效果：
-- 调整＋调整以外的怪兽2只
-- 这张卡同调召唤的场合，可以把自己的中央的主要怪兽区域1只怪兽当作调整使用。这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡同调召唤的场合才能发动。对方场上的全部表侧表示卡的效果无效化。
-- ②：自己·对方回合可以发动。和自己场上的「耀圣」怪兽相同纵列的对方场上的全部怪兽直到回合结束时不能作为融合·同调·超量·连接召唤的素材。
local s,id,o=GetID()
-- 初始化卡片效果：注册同调召唤手续（可把中央主要怪兽区的1只怪兽当作调整使用）、苏生限制、①同调召唤成功时无效对方场上表侧卡的效果，以及②二速封锁纵列对方怪兽作为额外召唤素材的效果。
function s.initial_effect(c)
	-- 定义同调召唤手续：1只满足 s.matfilter 的素材（调整或中央主要怪兽区怪兽）＋2只调整以外的怪兽。
	aux.AddSynchroMixProcedure(c,s.matfilter,nil,nil,aux.NonTuner(nil),2,2)
	c:EnableReviveLimit()
	-- ①：这张卡同调召唤的场合才能发动。对方场上的全部表侧表示卡的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"效果无效"
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.discon)
	e1:SetTarget(s.distg)
	e1:SetOperation(s.disop)
	c:RegisterEffect(e1)
	-- ②：自己·对方回合可以发动。和自己场上的「耀圣」怪兽相同纵列的对方场上的全部怪兽直到回合结束时不能作为融合·同调·超量·连接召唤的素材。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"不能作为素材"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e2:SetTarget(s.nstg)
	e2:SetOperation(s.nsop)
	c:RegisterEffect(e2)
end
-- 同调素材过滤函数：返回该怪兽是否是调整，或者其区域序号是否为2（自己主要怪兽区的中央格）。
function s.matfilter(c,syncard)
	return c:IsTuner(syncard) or c:GetSequence()==2
end
-- ①效果发动条件：检查这张卡是否是以同调召唤方式特殊召唤的。
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- ①效果的 target 函数：检查对方场上是否存在可无效的表侧表示卡，设置操作信息并向对方提示效果描述。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提检查：对方场上必须至少有1张满足 aux.NegateAnyFilter 的表侧表示卡。
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取对方场上全部可被无效效果的表侧表示卡组成卡片组 g。
	local g=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
	-- 设置当前连锁的操作信息：预计将卡片组 g 中全部卡片的效果无效化。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,g:GetCount(),0,0)
	-- 向对方玩家提示发动的是哪一个效果描述。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- ①效果的 operation 函数：取得对方场上全部可无效的表侧表示卡，逐一赋予效果无效（以及陷阱怪兽的怪兽效果无效）直至离场或变为里侧。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 效果处理时重新获取对方场上全部可被无效效果的表侧表示卡。
	local g=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
	-- 遍历对方场上需要被无效效果的每一张表侧表示卡 tc。
	for tc in aux.Next(g) do
		-- 使与 tc 相关的连锁效果无效化（在 tc 变为里侧表示等重置时解除）。
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 对方场上的全部表侧表示卡的效果无效化。（为 tc 附加不会无效化的 EFFECT_DISABLE）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 对方场上的全部表侧表示卡的效果无效化。（为 tc 附加不会无效化的 EFFECT_DISABLE_EFFECT，并设重置条件为变为里侧）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			-- 若 tc 是陷阱怪兽，使其作为陷阱怪兽的怪兽效果也无效化（附加不会无效化的 EFFECT_DISABLE_TRAPMONSTER）。
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e3)
		end
	end
end
-- 辅助过滤函数：判断卡片是否为控制者 tp 的怪兽区域中的怪兽。
function s.nsfilter(c,tp)
	return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
end
-- ②效果的「耀圣」怪兽过滤函数：检查是否是自己场上表侧表示的「耀圣」(0x1d8)怪兽，且同一纵列存在对方怪兽区的怪兽。
function s.cfilter(c,tp)
	local chk=c:GetColumnGroup():IsExists(s.nsfilter,1,nil,1-tp)
	return c:IsFaceup() and c:IsSetCard(0x1d8) and chk
end
-- ②效果的 target 函数：检查自己场上是否存在符合条件的「耀圣」怪兽，并向对方提示效果描述。
function s.nstg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提检查：自己主要怪兽区（及额外怪兽区）至少存在1只与对方怪兽同纵列的表侧「耀圣」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向对方玩家提示发动的是哪一个效果描述。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- ②效果的 operation 函数：收集所有与自己「耀圣」怪兽同纵列的对方怪兽，赋予其直到回合结束时不能作为连接·融合·同调·超量召唤素材的限制（注：其中 e1:SetRange(LOCATION_MZONE) 及克隆继承的 e3/e4/e5 缺少 EFFECT_FLAG_SINGLE_RANGE，导致该范围限制在引擎中实际无效）。
function s.nsop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取自己场上所有满足条件（表侧「耀圣」且同纵列有对方怪兽）的怪兽组 g。
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil,tp)
	if g:GetCount()==0 then return end
	local sg=Group.CreateGroup()
	-- 遍历自己场上符合条件的每只「耀圣」怪兽 tc。
	for tc in aux.Next(g) do
		local tg=tc:GetColumnGroup():Filter(s.nsfilter,nil,1-tp)
		Group.Merge(sg,tg)
	end
	-- 遍历需要被施加素材封锁的每只对方怪兽 tc。
	for tc in aux.Next(sg) do
		-- 和自己场上的「耀圣」怪兽相同纵列的对方场上的全部怪兽直到回合结束时不能作为融合·同调·超量·连接召唤的素材。（为 tc 注册不能作为连接素材的效果 e1；注意 e1:SetRange 缺少 EFFECT_FLAG_SINGLE_RANGE 属无效设置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
		e1:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
		-- 【真实脚本缺陷/冗余无效代码 YGO302】单卡永续效果 e1 调用了 SetRange(LOCATION_MZONE)，但未设置 EFFECT_FLAG_SINGLE_RANGE；ocgcore/effect.cpp 仅在带有该标志时才检查 in_range，因此此行范围限制完全不会生效。由于已有 RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END，且若强行补上 EFFECT_FLAG_SINGLE_RANGE 反而会使里侧怪兽不受影响（与 EFFECT_FLAG_SET_AVAILABLE 冲突），正确写法应删去该 SetRange 行。
		e1:SetRange(LOCATION_MZONE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(1)
		tc:RegisterEffect(e1)
		-- 【真实脚本缺陷/冗余无效代码 YGO332】克隆自 e1 的融合素材限制效果 e3 同样继承了缺少 EFFECT_FLAG_SINGLE_RANGE 的 SetRange(LOCATION_MZONE)，该范围限制不会生效，应在源头 e1 删去 SetRange。
		local e3=e1:Clone()
		e3:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
		e3:SetValue(s.fuslimit)
		tc:RegisterEffect(e3)
		-- 【真实脚本缺陷/冗余无效代码 YGO332】克隆自 e1 的同调素材限制效果 e4 同样继承了缺少 EFFECT_FLAG_SINGLE_RANGE 的 SetRange(LOCATION_MZONE)，该范围限制不会生效，应在源头 e1 删去 SetRange。
		local e4=e1:Clone()
		e4:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
		tc:RegisterEffect(e4)
		-- 【真实脚本缺陷/冗余无效代码 YGO332】克隆自 e1 的超量素材限制效果 e5 同样继承了缺少 EFFECT_FLAG_SINGLE_RANGE 的 SetRange(LOCATION_MZONE)，该范围限制不会生效，应在源头 e1 删去 SetRange。
		local e5=e1:Clone()
		e5:SetDescription(aux.Stringid(id,2))  --"「调狱神 朱诺拉」效果适用中"
		e5:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
		e5:SetProperty(EFFECT_FLAG_SET_AVAILABLE|EFFECT_FLAG_CLIENT_HINT)
		tc:RegisterEffect(e5)
	end
end
-- 融合素材限制的 Value 回调：仅当召唤类型为融合召唤（SUMMON_TYPE_FUSION）时返回 true（禁止作为融合召唤素材）。
function s.fuslimit(e,c,sumtype)
	return sumtype==SUMMON_TYPE_FUSION
end
