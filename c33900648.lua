--クリアー・ワールド
-- 效果：
-- 这张卡的控制者在每次自己结束阶段支付500基本分或把这张卡破坏。
-- ①：双方让自身场上的怪兽属性的以下效果对自身适用。
-- ●光：手卡全部持续公开。
-- ●暗：自己场上的怪兽是2只以上的场合，不能攻击宣言。
-- ●地：自己准备阶段把自己1只表侧守备表示怪兽破坏。
-- ●水：自己结束阶段选1张手卡丢弃。
-- ●炎：自己结束阶段受到1000伤害。
-- ●风：若不支付500基本分则不能把魔法卡发动。
function c33900648.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这张卡的控制者在每次自己结束阶段支付500基本分或把这张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(33900648,4))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c33900648.mtcon)
	e2:SetOperation(c33900648.mtop)
	c:RegisterEffect(e2)
	-- ●光：手卡全部持续公开。（e4约束控制者手卡，e4_克隆约束对方手卡）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_PUBLIC)
	e4:SetRange(LOCATION_FZONE)
	e4:SetTargetRange(LOCATION_HAND,0)
	e4:SetCondition(c33900648.lightcon1)
	c:RegisterEffect(e4)
	local e4_=e4:Clone()
	e4_:SetTargetRange(0,LOCATION_HAND)
	e4_:SetCondition(c33900648.lightcon2)
	c:RegisterEffect(e4_)
	-- ●暗：自己场上的怪兽是2只以上的场合，不能攻击宣言。（e5约束控制者，e6克隆约束对方）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD)
	e5:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e5:SetRange(LOCATION_FZONE)
	e5:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e5:SetTargetRange(1,0)
	e5:SetCondition(c33900648.darkcon1)
	c:RegisterEffect(e5)
	local e6=e5:Clone()
	e6:SetCondition(c33900648.darkcon2)
	e6:SetTargetRange(0,1)
	c:RegisterEffect(e6)
	-- ●地：自己准备阶段把自己1只表侧守备表示怪兽破坏。（注：e7是不入连锁的CONTINUOUS效果，SetCategory和EFFECT_FLAG_CARD_TARGET均属冗余设置）
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(33900648,1))  --"破坏"
	-- 【诊断确认 YGO402 Info】e7为不入连锁的EFFECT_TYPE_CONTINUOUS效果，SetCategory仅对入连锁效果有效（用于发动检测/AI分类），此处SetCategory(CATEGORY_DESTROY)属冗余无效代码，可移除。
	e7:SetCategory(CATEGORY_DESTROY)
	e7:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e7:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e7:SetRange(LOCATION_FZONE)
	e7:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e7:SetCountLimit(1)
	e7:SetCondition(c33900648.descon)
	e7:SetTarget(c33900648.destg)
	e7:SetOperation(c33900648.desop)
	c:RegisterEffect(e7)
	-- ●水：自己结束阶段选1张手卡丢弃。
	local e8=Effect.CreateEffect(c)
	e8:SetDescription(aux.Stringid(33900648,2))  --"丢弃手牌"
	-- 【诊断确认 YGO402 Info】e8为不入连锁的EFFECT_TYPE_CONTINUOUS效果，SetCategory仅对入连锁效果有效，此处SetCategory(CATEGORY_HANDES_SELF)属冗余无效代码，可移除。
	e8:SetCategory(CATEGORY_HANDES_SELF)
	e8:SetCode(EVENT_PHASE+PHASE_END)
	e8:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e8:SetRange(LOCATION_FZONE)
	e8:SetCountLimit(1)
	e8:SetCondition(c33900648.hdcon)
	e8:SetTarget(c33900648.hdtg)
	e8:SetOperation(c33900648.hdop)
	c:RegisterEffect(e8)
	-- ●炎：自己结束阶段受到1000伤害。
	local e9=Effect.CreateEffect(c)
	e9:SetDescription(aux.Stringid(33900648,3))  --"1000伤害"
	-- 【诊断确认 YGO402 Info】e9为不入连锁的EFFECT_TYPE_CONTINUOUS效果，SetCategory仅对入连锁效果有效，此处SetCategory(CATEGORY_DAMAGE)属冗余无效代码，可移除。
	e9:SetCategory(CATEGORY_DAMAGE)
	e9:SetCode(EVENT_PHASE+PHASE_END)
	e9:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e9:SetRange(LOCATION_FZONE)
	e9:SetCountLimit(1)
	e9:SetCondition(c33900648.damcon)
	e9:SetTarget(c33900648.damtg)
	e9:SetOperation(c33900648.damop)
	c:RegisterEffect(e9)
	-- ●风：若不支付500基本分则不能把魔法卡发动。（e10约束控制者，e11克隆约束对方）
	local e10=Effect.CreateEffect(c)
	e10:SetType(EFFECT_TYPE_FIELD)
	e10:SetCode(EFFECT_ACTIVATE_COST)
	e10:SetRange(LOCATION_FZONE)
	e10:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e10:SetTargetRange(1,0)
	e10:SetTarget(c33900648.actarget)
	e10:SetCondition(c33900648.windcon1)
	e10:SetCost(c33900648.costchk)
	e10:SetOperation(c33900648.costop)
	c:RegisterEffect(e10)
	local e11=e10:Clone()
	e11:SetTargetRange(0,1)
	e11:SetCondition(c33900648.windcon2)
	c:RegisterEffect(e11)
end
-- 维持代价条件mtcon：检查当前是否为控制者自己的回合结束阶段。
function c33900648.mtcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认当前回合玩家为这张卡的控制者。
	return Duel.GetTurnPlayer()==tp
end
-- 维持代价处理mtop：若控制者可支付500基本分且选择支付则支付500基本分，否则以REASON_COST破坏这张卡。
function c33900648.mtop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查控制者能否支付500基本分，并弹窗询问是否支付500基本分维持「清透世界」。
	if Duel.CheckLPCost(tp,500) and Duel.SelectYesNo(tp,aux.Stringid(33900648,0)) then  --"是否要支付500基本分维持「清透世界」？"
		-- 让控制者支付500基本分。
		Duel.PayLPCost(tp,500)
	else
		-- 不支付（或无法支付）基本分时，以代价原因破坏这张卡。
		Duel.Destroy(e:GetHandler(),REASON_COST)
	end
end
-- 属性检查辅助函数attributechk：若玩家受「清透恶龙」(97811903)影响则返回0；若受「清透壁」(6089145)影响则视为拥有全部六属性；否则合并该玩家场上所有表侧怪兽的属性位。
function c33900648.attributechk(tp)
	local attchk=0
	-- 若该玩家受97811903（清透恶龙）效果影响，则「清透世界」对其不适用，直接返回0。
	if Duel.IsPlayerAffectedByEffect(tp,97811903) then
		attchk=0
	-- 若该玩家受6089145（清透壁）效果影响，则视为同时适用全部六属性（光/暗/地/水/炎/风）效果。
	elseif Duel.IsPlayerAffectedByEffect(tp,6089145) then
		attchk=ATTRIBUTE_LIGHT|ATTRIBUTE_DARK|ATTRIBUTE_EARTH|ATTRIBUTE_WATER|ATTRIBUTE_FIRE|ATTRIBUTE_WIND
	else
		-- 获取该玩家怪兽区全部表侧表示怪兽。
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
		local tc=g:GetFirst()
		while tc do
			attchk=attchk|tc:GetAttribute()
			tc=g:GetNext()
		end
	end
	return attchk
end
-- 光属性适用条件lightcon1：检查控制者是否适用光属性效果。
function c33900648.lightcon1(e)
	local tp=e:GetHandlerPlayer()
	return c33900648.attributechk(tp)&ATTRIBUTE_LIGHT~=0
end
-- 光属性适用条件lightcon2：检查对方是否适用光属性效果。
function c33900648.lightcon2(e)
	local tp=e:GetHandlerPlayer()
	return c33900648.attributechk(1-tp)&ATTRIBUTE_LIGHT~=0
end
-- 暗属性适用条件darkcon1：检查控制者是否适用暗属性效果且自己场上怪兽达2只以上。
function c33900648.darkcon1(e)
	local tp=e:GetHandlerPlayer()
	return c33900648.attributechk(tp)&ATTRIBUTE_DARK~=0
		-- 确认控制者怪兽区怪兽数量在2只以上。
		and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)>=2
end
-- 暗属性适用条件darkcon2：检查对方是否适用暗属性效果且对方场上怪兽达2只以上。
function c33900648.darkcon2(e)
	local tp=e:GetHandlerPlayer()
	return c33900648.attributechk(1-tp)&ATTRIBUTE_DARK~=0
		-- 确认对方怪兽区怪兽数量在2只以上。
		and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>=2
end
-- 地属性适用条件descon：检查当前回合玩家是否适用地属性效果。
function c33900648.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家的属性集合中是否包含地属性。
	return c33900648.attributechk(Duel.GetTurnPlayer())&ATTRIBUTE_EARTH~=0
end
-- 过滤函数desfilter：判断怪兽是否为表侧守备表示。
function c33900648.desfilter(c)
	return c:IsPosition(POS_FACEUP_DEFENSE)
end
-- 地属性处理前检查destg：确认当前回合玩家场上有表侧守备表示怪兽，并向另一方提示将适用破坏效果。
function c33900648.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取当前回合玩家。
	local turnp=Duel.GetTurnPlayer()
	-- 检查当前回合玩家场上是否存在至少1只表侧守备表示怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c33900648.desfilter,turnp,LOCATION_MZONE,0,1,nil) end
	-- 向对方提示当前回合玩家即将适用“破坏”效果。
	Duel.Hint(HINT_OPSELECTED,1-turnp,aux.Stringid(33900648,1))  --"破坏"
end
-- 地属性处理desop：让当前回合玩家选择自己1只表侧守备表示怪兽并破坏。
function c33900648.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前回合玩家。
	local turnp=Duel.GetTurnPlayer()
	-- 向当前回合玩家发送选择提示信息：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,turnp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让当前回合玩家在自己怪兽区选择1只表侧守备表示怪兽。
	local tg=Duel.SelectMatchingCard(turnp,c33900648.desfilter,turnp,LOCATION_MZONE,0,1,1,nil)
	-- 向双方展示被选中将要破坏的怪兽动画。
	Duel.HintSelection(tg)
	-- 以效果原因破坏选中的表侧守备表示怪兽。
	Duel.Destroy(tg,REASON_EFFECT)
end
-- 水属性适用条件hdcon：检查当前回合玩家是否适用水属性效果。
function c33900648.hdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家的属性集合中是否包含水属性。
	return c33900648.attributechk(Duel.GetTurnPlayer())&ATTRIBUTE_WATER~=0
end
-- 水属性处理前检查hdtg：确认当前回合玩家至少有1张手卡，并向另一方提示将适用丢弃手牌效果。
function c33900648.hdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取当前回合玩家。
	local turnp=Duel.GetTurnPlayer()
	-- 检查当前回合玩家手卡数量是否大于0。
	if chk==0 then return Duel.GetFieldGroupCount(turnp,LOCATION_HAND,0)>0 end
	-- 向对方提示当前回合玩家即将适用“丢弃手牌”效果。
	Duel.Hint(HINT_OPSELECTED,1-turnp,aux.Stringid(33900648,2))  --"丢弃手牌"
end
-- 水属性处理hdop：让当前回合玩家选1张手卡丢弃。
function c33900648.hdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前回合玩家。
	local turnp=Duel.GetTurnPlayer()
	-- 让当前回合玩家以效果丢弃原因选1张手卡丢弃。
	Duel.DiscardHand(turnp,nil,1,1,REASON_EFFECT+REASON_DISCARD)
end
-- 炎属性适用条件damcon：检查当前回合玩家是否适用炎属性效果。
function c33900648.damcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家的属性集合中是否包含炎属性。
	return c33900648.attributechk(Duel.GetTurnPlayer())&ATTRIBUTE_FIRE~=0
end
-- 炎属性处理前检查damtg：必发伤害始终可执行，并向另一方提示将适用1000伤害效果。
function c33900648.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取当前回合玩家。
	local turnp=Duel.GetTurnPlayer()
	-- 向对方提示当前回合玩家即将适用“1000伤害”效果。
	Duel.Hint(HINT_OPSELECTED,1-turnp,aux.Stringid(33900648,3))  --"1000伤害"
end
-- 炎属性处理damop：给予当前回合玩家1000点效果伤害。
function c33900648.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前回合玩家。
	local turnp=Duel.GetTurnPlayer()
	-- 给予当前回合玩家1000点效果伤害。
	Duel.Damage(turnp,1000,REASON_EFFECT)
end
-- 风属性适用条件windcon1：检查控制者是否适用风属性效果。
function c33900648.windcon1(e)
	local tp=e:GetHandlerPlayer()
	return bit.band(c33900648.attributechk(tp),ATTRIBUTE_WIND)~=0
end
-- 风属性适用条件windcon2：检查对方是否适用风属性效果。
function c33900648.windcon2(e)
	local tp=e:GetHandlerPlayer()
	return bit.band(c33900648.attributechk(1-tp),ATTRIBUTE_WIND)~=0
end
-- 风属性代价目标过滤actarget：仅对魔法卡的发动(EFFECT_TYPE_ACTIVATE且TYPE_SPELL)附加支付代价要求。
function c33900648.actarget(e,te,tp)
	return te:IsHasType(EFFECT_TYPE_ACTIVATE) and te:IsActiveType(TYPE_SPELL)
end
-- 风属性代价检查costchk：检查欲发动魔法卡的玩家是否能支付500基本分。
function c33900648.costchk(e,te_or_c,tp)
	-- 返回该玩家是否拥有足够的500基本分用于支付。
	return Duel.CheckLPCost(tp,500)
end
-- 风属性代价支付costop：让发动魔法卡的玩家支付500基本分。
function c33900648.costop(e,tp,eg,ep,ev,re,r,rp)
	-- 让该玩家支付500基本分。
	Duel.PayLPCost(tp,500)
end
