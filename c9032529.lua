--天使の涙
-- 效果：
-- ①：选自己1张手卡加入对方手卡。那之后，自己回复2000基本分。
function c9032529.initial_effect(c)
	-- ①：选自己1张手卡加入对方手卡。那之后，自己回复2000基本分。【脚本缺陷 YGO402】效果 e1 的 SetCategory 仅设置了 CATEGORY_RECOVER，未包含 CATEGORY_TOHAND，但 Operation 调用了 Duel.SendtoHand 将自己1张手卡加入对方手卡；尽管该操作不涉及卡组/墓地（不会触发灰流丽等），但严格按引擎规范与依赖 CATEGORY_TOHAND 分类的判定仍属分类漏标。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetTarget(c9032529.target)
	e1:SetOperation(c9032529.activate)
	c:RegisterEffect(e1)
end
-- 发动检查与操作信息设置函数：确认自己至少有1张手卡，并将自己设置为对象玩家、2000设为参数，登记回复2000基本分的操作信息。
function c9032529.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己手卡数量大于0。
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0 end
	-- 将当前连锁的对象玩家设置为发动玩家 tp。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为回复数值 2000。
	Duel.SetTargetParam(2000)
	-- 登记当前连锁的回复（CATEGORY_RECOVER）操作信息，预计回复值为 tp 的 2000 基本分。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,2000)
end
-- 效果处理函数：获取对象玩家 p 和参数 d，从 p 的手卡中选1张加入对方手卡，成功后洗切 p 的手卡并打断效果时点，再使 p 回复 d（2000）点基本分。
function c9032529.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取得对象玩家 p 和对象参数 d（2000）。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 获取玩家 p 的全部手卡作为可选卡片组 g。
	local g=Duel.GetFieldGroup(p,LOCATION_HAND,0)
	if g:GetCount()==0 then return end
	-- 向玩家 p 发送提示：请选择要交给对方的手卡。
	Duel.Hint(HINT_SELECTMSG,p,aux.Stringid(9032529,0))  --"请选择要交给对方的手卡"
	local sg=g:Select(p,1,1,nil)
	-- 让玩家 p 选出的1张手卡 sg 以效果原因加入对方（1-p）手卡，并判断是否成功移动。【脚本缺陷 YGO402】所属效果 e1 调用了 Duel.SendtoHand，但 SetCategory 未包含 CATEGORY_TOHAND（仅设置了 CATEGORY_RECOVER），且未设置对应 OperationInfo；虽然本操作是手卡转移至对方手卡（不从卡组或墓地检索），建议补充 CATEGORY_TOHAND 以保证效果分类完整。
	if Duel.SendtoHand(sg,1-p,REASON_EFFECT)~=0 then
		-- 手动洗切玩家 p 的手卡以重置手卡顺序状态。
		Duel.ShuffleHand(p)
		-- 中断当前效果处理（使“加入对方手卡”与后续“回复基本分”视为不同时处理，符合“那之后”文本）。
		Duel.BreakEffect()
		-- 使玩家 p 以效果原因回复 d（2000）点基本分。
		Duel.Recover(p,d,REASON_EFFECT)
	end
end
