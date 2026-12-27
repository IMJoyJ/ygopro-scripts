--魔力無力化の仮面
-- 效果：
-- 选1张场上的表侧表示的魔法卡。被选的魔法卡的控制者在自己的每次准备阶段受到500分的伤害。指定的卡的场上不存在的时候，这张卡破坏。
function c20765952.initial_effect(c)
	-- 选1张场上的表侧表示的魔法卡。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c20765952.target)
	e1:SetOperation(c20765952.operation)
	c:RegisterEffect(e1)
	-- 被选的魔法卡的控制者在自己的每次准备阶段受到500分的伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(20765952,0))  --"LP伤害"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c20765952.damcon)
	e2:SetTarget(c20765952.damtg)
	e2:SetOperation(c20765952.damop)
	c:RegisterEffect(e2)
	-- 指定的卡的场上不存在的时候，这张卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCondition(c20765952.descon)
	e3:SetOperation(c20765952.desop)
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选场上的表侧表示的魔法卡。
function c20765952.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_SPELL)
end
-- 发动时取对象处理：检查场上是否存在除自身以外的表侧表示魔法卡，并选择1张作为对象。
function c20765952.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and c20765952.filter(chkc) and chkc~=c end
	-- 发动条件检查：确认场上是否存在至少1张满足filter且不是此卡自身的表侧表示魔法卡可供取对象。
	if chk==0 then return Duel.IsExistingTarget(c20765952.filter,tp,LOCATION_SZONE,LOCATION_SZONE,1,c) end
	-- 向发动玩家tp发送选择对象提示信息（"请选择效果的对象"）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让tp从双方魔法与陷阱区选择1张满足filter且不是此卡自身的卡作为本次连锁的对象。
	Duel.SelectTarget(tp,c20765952.filter,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,c)
end
-- 效果处理：若此卡与对象卡均与效果保持联系且对象仍为表侧表示，则将对象卡设为该永续陷阱的永续对象。
function c20765952.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的第一个对象卡。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		c:SetCardTarget(tc)
	end
end
-- 效果e2的发动条件：此卡存在永续对象且当前是此卡控制者的回合。
function c20765952.damcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	-- 判定存在永续对象tc且当前回合玩家是此卡的控制者（注：按卡文“被选的魔法卡的控制者在自己的每次准备阶段受到500分的伤害”，此处写成了检测e:GetHandlerPlayer()即此卡控制者的回合，而非tc:GetControler()，在指定对方魔法卡时回合归属判定与卡文存在偏差）。
	return tc and Duel.IsTurnPlayer(e:GetHandlerPlayer())
end
-- 效果e2的target函数：指定伤害玩家对象为永续对象卡的控制者，参数为500并登记伤害操作信息。
function c20765952.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local tc=e:GetHandler():GetFirstCardTarget()
	-- 将本次连锁的对象玩家设为永续对象卡tc的当前控制者。
	Duel.SetTargetPlayer(tc:GetControler())
	-- 将本次连锁的对象参数（伤害数值）设为500。
	Duel.SetTargetParam(500)
	-- 登记本次连锁的伤害操作信息：对tc的当前控制者造成500点效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tc:GetControler(),500)
end
-- 效果e2的处理函数：读取连锁目标玩家与伤害值并造成效果伤害。
function c20765952.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家p与对象参数d（伤害值500）。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 【真实脚本缺陷·YGO402】对玩家p造成d点效果伤害。问题：e2在initial_effect中漏写了e2:SetCategory(CATEGORY_DAMAGE)，仅在damtg中调用了SetOperationInfo。影响：依赖Effect:IsHasCategory(CATEGORY_DAMAGE)进行检测或筛选的效果/AI逻辑可能无法正确识别e2为伤害效果。修复：在注册e2时补充e2:SetCategory(CATEGORY_DAMAGE)。
	Duel.Damage(p,d,REASON_EFFECT)
end
-- 效果e3的发动条件：此卡未处于预定被破坏状态，且存在永续对象同时离场卡片组eg中包含该对象卡。
function c20765952.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsStatus(STATUS_DESTROY_CONFIRMED) then return false end
	local tc=c:GetFirstCardTarget()
	return tc and eg:IsContains(tc)
end
-- 效果e3的处理函数：永续对象离场时破坏此卡。
function c20765952.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果破坏原因将此卡破坏送去墓地。
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
