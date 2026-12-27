--PSYフレームロード・Ζ
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- ①：1回合1次，以对方场上1只特殊召唤的表侧攻击表示怪兽为对象才能发动。那只怪兽和场上的这张卡直到下次的自己准备阶段除外。这个效果在对方回合也能发动。
-- ②：这张卡在墓地存在的场合，以这张卡以外的自己墓地1张「PSY骨架」卡为对象才能发动。这张卡回到额外卡组，作为对象的卡加入手卡。
local s,id,o=GetID()
-- 注册 PSY骨架王·Ζ 的同调召唤手续、复苏限制以及①②两个效果（注：第17行 e1:SetHintTiming 存在位掩码重复相加进位缺陷，详见第17行注释）
function c37192109.initial_effect(c)
	-- 调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：1回合1次，以对方场上1只特殊召唤的表侧攻击表示怪兽为对象才能发动。那只怪兽和场上的这张卡直到下次的自己准备阶段除外。这个效果在对方回合也能发动。（注：第17行 SetHintTiming 存在位掩码重复相加进位缺陷，详见第17行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(37192109,0))  --"对方怪兽和这张卡除外"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EVENT_FREE_CHAIN)
	-- 【真实缺陷 / LUA111】位掩码加法中重复相加了 TIMING_END_PHASE（0x20），且 TIMINGS_CHECK_MONSTER 为 0x1c0：实际算出 0x1c0+0x20+0x20=0x200，恰好丢失了 TIMING_END_PHASE(0x20) 并连环进位吞掉了原本包含的 TIMING_SUMMON(0x40)、TIMING_SPSUMMON(0x80)、TIMING_FLIPSUMMON(0x100)，错误变成了单一的 TIMING_MSET(0x200，盖放怪兽时点)！虽不影响强开时点手动发动，但默认时点提示全错。应改为 e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)（值为 0x1e0）或改用按位或 '|'。
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE+TIMING_END_PHASE)
	e1:SetCountLimit(1)
	e1:SetTarget(c37192109.rmtg)
	e1:SetOperation(c37192109.rmop)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合，以这张卡以外的自己墓地1张「PSY骨架」卡为对象才能发动。这张卡回到额外卡组，作为对象的卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(37192109,1))  --"「PSY骨架」卡回到手卡"
	e2:SetCategory(CATEGORY_TOEXTRA+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetTarget(c37192109.thtg)
	e2:SetOperation(c37192109.thop)
	c:RegisterEffect(e2)
end
-- 过滤条件：表侧攻击表示、可以除外且为特殊召唤的怪兽
function c37192109.rmfilter(c)
	return c:IsPosition(POS_FACEUP_ATTACK) and c:IsAbleToRemove()
		and c:IsSummonType(SUMMON_TYPE_SPECIAL)
end
-- 检查自身是否可除外、对方怪兽区是否存在可成为效果对象的特殊召唤表侧攻击表示怪兽
function c37192109.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c37192109.rmfilter(chkc) end
	if chk==0 then return e:GetHandler():IsAbleToRemove()
		-- 检查对方怪兽区是否存在至少1只满足过滤条件且可成为效果对象的怪兽
		and Duel.IsExistingTarget(c37192109.rmfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动玩家发送选择要除外的卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让发动玩家从对方怪兽区选择1只满足过滤条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c37192109.rmfilter,tp,0,LOCATION_MZONE,1,1,nil)
	g:AddCard(e:GetHandler())
	-- 登记当前连锁的除外操作信息（预计将对象怪兽和这张卡共2只除外）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,2,0,0)
end
-- 效果①的处理函数：若自身和对象均仍与本效果有联系，则将2只暂时除外，并注册延迟的全局效果使其在下次自己准备阶段返回场上
function c37192109.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本连锁中指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or not tc:IsRelateToEffect(e) then return end
	local g=Group.FromCards(c,tc)
	-- 将自身和对象怪兽以暂时除外方式除外（若成功除外至少1只则继续）
	if Duel.Remove(g,0,REASON_EFFECT+REASON_TEMPORARY)~=0 then
		local fid=c:GetFieldID()
		local rct=1
		-- 若当前正是自己的准备阶段，则需要将返回标记计数设为2以跳过本次准备阶段、等到下次自己准备阶段再返回
		if Duel.GetTurnPlayer()==tp and Duel.GetCurrentPhase()==PHASE_STANDBY then rct=2 end
		-- 获取刚才实际被除外的卡片组（用于后续追踪并返回场上）
		local og=Duel.GetOperatedGroup()
		if c:GetOriginalCode()~=id then
			og:RemoveCard(c)
		end
		local oc=og:GetFirst()
		while oc do
			oc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN,0,rct,fid)
			oc=og:GetNext()
		end
		og:KeepAlive()
		-- 注册全局持续效果：在下次自己准备阶段触发 retcon/retop，将带有对应标记的除外怪兽返回场上；并在下方包含效果②的过滤、取对象及回到额外卡组并回收卡片的处理函数
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
		e1:SetCountLimit(1)
		e1:SetLabel(fid)
		e1:SetLabelObject(og)
		e1:SetCondition(c37192109.retcon)
		e1:SetOperation(c37192109.retop)
		-- 判断当前是否处于自己回合的准备阶段（若如此则需跳过本回合准备阶段并设重置计数为2）
		if Duel.GetTurnPlayer()==tp and Duel.GetCurrentPhase()==PHASE_STANDBY then
			e1:SetReset(RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN,2)
			-- 记录当前回合数，避免在同一个准备阶段内立刻触发返回
			e1:SetValue(Duel.GetTurnCount())
		else
			e1:SetReset(RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN)
			e1:SetValue(0)
		end
		-- 向发动玩家注册负责在下次自己准备阶段归还怪兽的全局效果
		Duel.RegisterEffect(e1,tp)
	end
end
-- 过滤条件：检查卡片是否带有与本次除外对应的 FieldID 标记
function c37192109.retfilter(c,fid)
	return c:GetFlagEffectLabel(37192109)==fid
end
-- 归还效果的触发条件：必须为自己回合且非记录的同一回合；若追踪的卡片组中已无带标记的卡则销毁卡组并重置本效果
function c37192109.retcon(e,tp,eg,ep,ev,re,r,rp)
	-- 若不是自己的回合，或仍处于除外当回合的准备阶段，则返回 false 不归还
	if Duel.GetTurnPlayer()~=tp or Duel.GetTurnCount()==e:GetValue() then return false end
	local g=e:GetLabelObject()
	if not g:IsExists(c37192109.retfilter,1,nil,e:GetLabel()) then
		g:DeleteGroup()
		e:Reset()
		return false
	else return true end
end
-- 归还效果的处理函数：筛选出仍带有对应标记的卡片，销毁追踪组后逐一返回场上
function c37192109.retop(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	local sg=g:Filter(c37192109.retfilter,nil,e:GetLabel())
	g:DeleteGroup()
	local tc=sg:GetFirst()
	while tc do
		-- 将符合条件的暂时除外怪兽返回到场上
		Duel.ReturnToField(tc)
		tc=sg:GetNext()
	end
end
-- 过滤条件：「PSY骨架」（0xc1）字段且可以加入手卡的卡
function c37192109.thfilter(c)
	return c:IsSetCard(0xc1) and c:IsAbleToHand()
end
-- 检查自身是否可回到额外卡组且自己墓地是否存在这张卡以外的「PSY骨架」卡作为对象
function c37192109.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c37192109.thfilter(chkc) and chkc~=e:GetHandler() end
	if chk==0 then return e:GetHandler():IsAbleToExtra()
		-- 检查自己墓地（排除自身）是否存在至少1张满足过滤条件且可成为效果对象的「PSY骨架」卡
		and Duel.IsExistingTarget(c37192109.thfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 向发动玩家发送选择要加入手卡的卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动玩家从自己墓地选择1张这张卡以外的「PSY骨架」卡作为效果对象
	local g=Duel.SelectTarget(tp,c37192109.thfilter,tp,LOCATION_GRAVE,0,1,1,e:GetHandler())
	-- 登记当前连锁的加入手卡操作信息（目标为所选的「PSY骨架」卡）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 登记当前连锁的回到额外卡组操作信息（目标为墓地的这张卡自身）
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,e:GetHandler(),1,0,0)
end
-- 效果②的处理函数：若自身仍与本效果有联系且成功回到额外卡组，则将作为对象的墓地「PSY骨架」卡加入手卡
function c37192109.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁中指定的对象卡片
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	-- 检查自身仍与本效果有联系并尝试将其返回额外卡组（SEQ_DECKSHUFFLE 对额外卡组怪兽即返回额外卡组）
	if c:IsRelateToEffect(e) and Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0
		and c:IsLocation(LOCATION_EXTRA) and tc:IsRelateToEffect(e) then
		-- 将作为对象的墓地「PSY骨架」卡加入其持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
