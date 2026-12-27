--DDD超死偉王パープリッシュ・ヘル・アーマゲドン
-- 效果：
-- ←1 【灵摆】 1→
-- ①：1回合1次，自己的「DDD」融合怪兽和对方怪兽进行战斗的伤害计算前才能发动。那只对方怪兽的攻击力直到回合结束时下降1000。
-- 【怪兽效果】
-- 「DDD」怪兽×2
-- 这个卡名的①的怪兽效果1回合只能使用1次。
-- ①：以对方场上1只攻击表示怪兽为对象才能发动。那只怪兽破坏，给与对方破坏的怪兽的原本攻击力一半数值的伤害。
-- ②：对方怪兽进行战斗的伤害计算前才能发动。那只对方怪兽的攻击力直到伤害步骤结束时变成原本数值。
-- ③：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
function c84569886.initial_effect(c)
	c:EnableReviveLimit()
	-- 为灵摆怪兽添加灵摆属性（灵摆召唤等），第二参数为 false 表示不自动注册灵摆卡“卡的发动”默认效果（此处由卡片自身框架另行处理或按需启用）。
	aux.EnablePendulumAttribute(c,false)
	-- 指定融合召唤素材要求：「DDD」(0x10af)字段怪兽2只（允许使用简易融合等规则）。
	aux.AddFusionProcFunRep(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x10af),2,true)
	-- 【灵摆效果】①：1回合1次，自己的「DDD」融合怪兽和对方怪兽进行战斗的伤害计算前才能发动。那只对方怪兽的攻击力直到回合结束时下降1000。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(84569886,0))
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_CONFIRM)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c84569886.atkcon1)
	e1:SetOperation(c84569886.atkop1)
	c:RegisterEffect(e1)
	-- 【怪兽效果】①：以对方场上1只攻击表示怪兽为对象才能发动。那只怪兽破坏，给与对方破坏的怪兽的原本攻击力一半数值的伤害。（这个卡名的①的怪兽效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(84569886,1))  --"对方怪兽破坏"
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,84569886)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c84569886.destg)
	e2:SetOperation(c84569886.desop)
	c:RegisterEffect(e2)
	-- 【怪兽效果】②：对方怪兽进行战斗的伤害计算前才能发动。那只对方怪兽的攻击力直到伤害步骤结束时变成原本数值。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(84569886,2))
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_CONFIRM)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c84569886.atkcon2)
	e3:SetOperation(c84569886.atkop2)
	c:RegisterEffect(e3)
	-- 【怪兽效果】③：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(84569886,3))
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetCode(EVENT_DESTROYED)
	e6:SetProperty(EFFECT_FLAG_DELAY)
	e6:SetCondition(c84569886.pencon)
	e6:SetTarget(c84569886.pentg)
	e6:SetOperation(c84569886.penop)
	c:RegisterEffect(e6)
end
-- 灵摆①效果的发动条件：确认进行战斗的双方怪兽存在且均为表侧表示、与战斗有联系，自己一方为「DDD」融合怪兽，对方一方当前攻击力大于0。
function c84569886.atkcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗中的攻击怪兽。
	local a=Duel.GetAttacker()
	local d=a:GetBattleTarget()
	if a:IsControler(1-tp) then a,d=d,a end
	return a and d and a:IsFaceup() and a:IsRelateToBattle() and a:IsSetCard(0x10af) and a:IsType(TYPE_FUSION)
		and d:IsFaceup() and d:IsRelateToBattle() and d:GetAttack()>0 and a:GetControler()~=d:GetControler()
end
-- 灵摆①效果的处理函数：确认自身与效果有联系且对方怪兽仍在战斗中并表侧表示，给对方怪兽赋予直到回合结束时攻击力下降1000的效果。
function c84569886.atkop1(e,tp,ep,ev,re,r,rp)
	-- 获取本次战斗中的攻击怪兽。
	local a=Duel.GetAttacker()
	local d=a:GetBattleTarget()
	if a:IsControler(1-tp) then a,d=d,a end
	if e:GetHandler():IsRelateToEffect(e)
		and d:IsFaceup() and d:IsRelateToBattle() then
		-- 创建并注册单卡永续效果：使那只对方怪兽的攻击力直到回合结束时（RESET_PHASE+PHASE_END）下降1000。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-1000)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		d:RegisterEffect(e1)
	end
end
-- 怪兽①效果的对象检查与信息登记函数：验证对方场上存在表侧攻击表示怪兽，选1只作为对象并按其原本攻击力一半（最小为0）登记破坏与效果伤害信息。
function c84569886.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsPosition(POS_FACEUP_ATTACK) end
	-- 发动合法性检查：确认对方怪兽区是否存在至少1只表侧攻击表示（POS_FACEUP_ATTACK）的怪兽可作为对象。
	if chk==0 then return Duel.IsExistingTarget(Card.IsPosition,tp,0,LOCATION_MZONE,1,nil,POS_FACEUP_ATTACK) end
	-- 向发动玩家发送提示信息，要求选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让发动玩家选择对方场上1只表侧攻击表示怪兽并设置为本连锁的对象。
	local g=Duel.SelectTarget(tp,Card.IsPosition,tp,0,LOCATION_MZONE,1,1,nil,POS_FACEUP_ATTACK)
	local atk=math.floor(g:GetFirst():GetBaseAttack()/2)
	if atk<0 then atk=0 end
	-- 登记本连锁的操作信息：将选中的对象怪兽 g（1只）破坏（CATEGORY_DESTROY）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 登记本连锁的操作信息：将给与对方 atk 数值的效果伤害（CATEGORY_DAMAGE）。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,atk)
end
-- 怪兽①效果的处理函数：若对象仍与效果有联系，取其原本攻击力一半（最小为0），破坏该怪兽且仅当破坏成功时给与对方该数值的伤害。
function c84569886.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的连锁对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		local atk=math.floor(tc:GetBaseAttack()/2)
		if atk<0 then atk=0 end
		-- 以效果原因破坏对象怪兽，并判断实际破坏数量是否不为0（成功破坏才执行后续烧血）。
		if Duel.Destroy(tc,REASON_EFFECT)~=0 then
			-- 给与对方玩家等于被破坏怪兽原本攻击力一半（向下取整，最小0）数值的效果伤害。
			Duel.Damage(1-tp,atk,REASON_EFFECT)
		end
	end
end
-- 怪兽②效果的发动条件：定位战斗中的对方怪兽，确认其存在且当前攻击力不等于原本攻击力。
function c84569886.atkcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗中的攻击怪兽。
	local a=Duel.GetAttacker()
	local d=a:GetBattleTarget()
	if a:IsControler(tp) then a,d=d,a end
	return a and a:IsControler(1-tp) and not a:IsAttack(a:GetBaseAttack())
end
-- 怪兽②效果的处理函数：定位战斗中的对方怪兽，若其表侧表示且攻击力不等于原本数值，则将其攻击力设为原本攻击力。【脚本缺陷/YGO334】：内层效果 e1 在 EVENT_BATTLE_CONFIRM 回调中使用了裸 PHASE_DAMAGE_CAL 重置，存在泄漏风险且与卡文持续时间不符，详见第109行注释。
function c84569886.atkop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗中的攻击怪兽。
	local tc=Duel.GetAttacker()
	if tc:IsControler(tp) then tc=tc:GetBattleTarget() end
	if tc and tc:IsFaceup() and not tc:IsAttack(tc:GetBaseAttack()) then
		-- 创建并注册单卡永续效果：使那只对方怪兽的攻击力变成其原本攻击力（EFFECT_SET_ATTACK_FINAL），试图持续到伤害步骤结束。【脚本缺陷/YGO334】：Reset 写成裸 PHASE_DAMAGE_CAL，不仅与卡文“直到伤害步骤结束时”不符，在攻击被取消时也不会重置而永久泄漏。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(tc:GetBaseAttack())
		-- 设置攻击力变更效果的重置时机。【脚本缺陷/YGO334】：e3 触发时点为 EVENT_BATTLE_CONFIRM，早于进入 PHASE_DAMAGE_CAL；经查 ocgcore/processor.cpp，若在进入 PHASE_DAMAGE_CAL 前攻击被无效、回卷或离场（STATUS_ATTACK_CANCELED），引擎会直接跳过 reset_phase(PHASE_DAMAGE_CAL)，导致该效果永久残留在怪兽上泄漏。同时卡文②要求持续“直到伤害步骤结束时”，正确写法应使用 RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE（或至少补充 +PHASE_DAMAGE）。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE_CAL)
		tc:RegisterEffect(e1)
	end
end
-- 怪兽③效果的发动条件：确认自身此前位于怪兽区域且当前处于表侧表示（通常为表侧破坏进入额外卡组）。
function c84569886.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
-- 怪兽③效果的发动检查函数：确认自己左右灵摆区域至少有1个空位。
function c84569886.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：检测自己灵摆区域序号0或序号1是否至少有一处可用。
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
-- 怪兽③效果的处理函数：若自身仍与本效果有联系，将其表侧表示放置到自己的灵摆区域。
function c84569886.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡表侧表示移动到发动玩家自己的灵摆区域（LOCATION_PZONE）并立刻适用其灵摆效果。
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
