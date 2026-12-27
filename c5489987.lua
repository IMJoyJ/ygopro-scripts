--花札衛－桜に幕－
-- 效果：
-- 这张卡不能通常召唤。这张卡的①的效果可以特殊召唤。
-- ①：把手卡的这张卡给对方观看才能发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，这张卡特殊召唤。不是的场合，那张卡和这张卡送去墓地。
-- ②：自己的「花札卫」怪兽和对方怪兽进行战斗的从伤害步骤开始时到伤害计算前，把这张卡从手卡丢弃才能发动。那只进行战斗的自己怪兽的攻击力直到回合结束时上升1000。
function c5489987.initial_effect(c)
	c:EnableReviveLimit()
	-- ①：把手卡的这张卡给对方观看才能发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，这张卡特殊召唤。不是的场合，那张卡和这张卡送去墓地。（注：e1:SetCategory漏写了CATEGORY_TOGRAVE，见第58行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(5489987,0))
	e1:SetCategory(CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCost(c5489987.drcost)
	e1:SetTarget(c5489987.drtg)
	e1:SetOperation(c5489987.drop)
	c:RegisterEffect(e1)
	-- ②：自己的「花札卫」怪兽和对方怪兽进行战斗的从伤害步骤开始时到伤害计算前，把这张卡从手卡丢弃才能发动。那只进行战斗的自己怪兽的攻击力直到回合结束时上升1000。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(5489987,1))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_HAND)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetHintTiming(TIMING_DAMAGE_STEP)
	e2:SetCondition(c5489987.atkcon)
	e2:SetCost(c5489987.atkcost)
	e2:SetOperation(c5489987.atkop)
	c:RegisterEffect(e2)
end
-- 效果①的代价函数：确认此卡在手卡处于非公开状态，以此作为展示（给对方观看）的发动前提。
function c5489987.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 效果①的发动合法性校验函数：检查自己能抽1张卡、怪兽区有空位且此卡可按自身条件特殊召唤。
function c5489987.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：自己是否可以效果抽1张卡，以及自己怪兽区是否还有空位。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false) end
	-- 将本次连锁的对象玩家设为自己（tp）。
	Duel.SetTargetPlayer(tp)
	-- 将本次连锁的对象参数（抽卡数量）设为1。
	Duel.SetTargetParam(1)
	-- 登记操作信息：预计由自己（tp）抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果①的处理函数：抽1张卡并给对方确认，若为「花札卫」怪兽则特殊召唤自身并完成正规召唤程序，否则将抽到的卡与自身送去墓地，最后洗切手卡。
function c5489987.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家（p）与抽卡数量（d）。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p效果抽d张卡，若实际抽卡成功（数量不为0）则继续后续确认与分支处理。
	if Duel.Draw(p,d,REASON_EFFECT)~=0 then
		local c=e:GetHandler()
		-- 获取刚才抽卡操作实际抽到的卡片组（g）。
		local g=Duel.GetOperatedGroup()
		local tc=g:GetFirst()
		-- 将抽到的卡片（tc）给对方确认。
		Duel.ConfirmCards(1-tp,tc)
		-- 中断当前效果处理，使后续特殊召唤或送去墓地视为与抽卡不同时处理。
		Duel.BreakEffect()
		if tc:IsType(TYPE_MONSTER) and tc:IsSetCard(0xe6) then
			if c:IsRelateToEffect(e) then
				-- 将此卡无视召唤条件（因自身标记了EnableReviveLimit）特殊召唤到自己场上表侧表示，并判断是否成功。
				if Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP)~=0 then
					c:CompleteProcedure()
				end
			end
		else
			if c:IsRelateToEffect(e) then
				g:AddCard(c)
			end
			-- 抽到的不是「花札卫」怪兽的分支：将抽到的卡与（若仍与效果关联的）此卡一起送去墓地。【真实缺陷(YGO402)】e1:SetCategory仅设置了CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_TOGRAVE，可能导致依赖Effect.IsHasCategory(CATEGORY_TOGRAVE)的检测逻辑漏判；建议补充CATEGORY_TOGRAVE。
			Duel.SendtoGrave(g,REASON_EFFECT)
		end
		-- 手动洗切自己的手卡（重置手卡公开状态）。
		Duel.ShuffleHand(tp)
	end
end
-- 效果②的发动条件函数：确认处于伤害步骤且伤害计算前、存在战斗对象怪兽，定位己方进行战斗的怪兽并记录到LabelObject，检查其为表侧表示的「花札卫」怪兽且仍与战斗关联。
function c5489987.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前的决斗阶段。
	local phase=Duel.GetCurrentPhase()
	-- 检查当前是否为伤害步骤（PHASE_DAMAGE）且尚未进行伤害计算。
	if phase~=PHASE_DAMAGE or Duel.IsDamageCalculated() then return false end
	-- 获取当前被攻击的目标怪兽。
	local tc=Duel.GetAttackTarget()
	if not tc then return false end
	-- 若被攻击的目标是对方怪兽，说明自己怪兽是攻击方，将tc切换为攻击怪兽。
	if tc:IsControler(1-tp) then tc=Duel.GetAttacker() end
	e:SetLabelObject(tc)
	return tc:IsFaceup() and tc:IsSetCard(0xe6) and tc:IsRelateToBattle()
end
-- 效果②的代价函数：检查此卡是否可以从手卡丢弃，并作为代价将其丢弃送去墓地。
function c5489987.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDiscardable() end
	-- 以代价丢弃的方式将手卡的这张卡送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
end
-- 效果②的处理函数：读取LabelObject中的己方战斗怪兽，若其仍在战斗中、表侧表示且由自己控制，则赋予攻击力直到回合结束上升1000的效果。
function c5489987.atkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:IsRelateToBattle() and tc:IsFaceup() and tc:IsControler(tp) then
		-- 那只进行战斗的自己怪兽的攻击力直到回合结束时上升1000。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(1000)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
