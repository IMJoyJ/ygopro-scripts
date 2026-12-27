--ズバババスター
-- 效果：
-- 这张卡给与对方基本分战斗伤害的伤害步骤结束时，场上表侧表示存在的1只攻击力最低的怪兽破坏，这张卡的攻击力下降800。
function c57036718.initial_effect(c)
	-- 记录自身是否给与对方基本分战斗伤害的辅助永续效果（不入连锁），在伤害步骤期间为自身注册 FlagEffect 以供后续诱发判定
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_BATTLE_DAMAGE)
	e1:SetOperation(c57036718.damop)
	c:RegisterEffect(e1)
	-- 这张卡给与对方基本分战斗伤害的伤害步骤结束时，场上表侧表示存在的1只攻击力最低的怪兽破坏，这张卡的攻击力下降800。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(57036718,0))  --"破坏"
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_DAMAGE_STEP_END)
	e2:SetCondition(c57036718.descon)
	e2:SetTarget(c57036718.destg)
	e2:SetOperation(c57036718.desop)
	c:RegisterEffect(e2)
end
-- 战斗伤害触发时给自身登记标识效果 57036718（随标准离场/里侧事件或伤害步骤结束重置）
function c57036718.damop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(57036718,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE,0,1)
end
-- 诱发条件：检查自身在本次伤害步骤中是否已登记过 57036718 标识效果（即确实造成过战斗伤害）
function c57036718.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(57036718)~=0
end
-- 筛选条件：场上表侧表示的怪兽
function c57036718.filter(c)
	return c:IsFaceup()
end
-- 发动信息设置函数：必发效果始终可发动；若场上有表侧表示怪兽则找出攻击力最低的怪兽组并登记破坏操作信息
function c57036718.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取双方怪兽区域全部表侧表示的怪兽
	local g=Duel.GetMatchingGroup(c57036718.filter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if g:GetCount()==0 then return end
	local tg=g:GetMinGroup(Card.GetAttack)
	-- 登记破坏操作信息（CATEGORY_DESTROY），目标设为当前攻击力最低的怪兽组，数量记为1
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tg,1,0,0)
end
-- 效果处理函数：破坏场上表侧表示攻击力最低的1只怪兽（并列时由己方选择1只），并使自身攻击力下降800（第52行攻守变化缺少 RESET_DISABLE 存在缺陷）
function c57036718.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区域全部表侧表示的怪兽
	local g=Duel.GetMatchingGroup(c57036718.filter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if g:GetCount()>0 then
		local tg=g:GetMinGroup(Card.GetAttack)
		if tg:GetCount()>1 then
			-- 当攻击力最低的怪兽不止1只时，向己方发送选择提示“请选择要破坏的卡”
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			local sg=tg:Select(tp,1,1,nil)
			-- 将己方从并列最低攻击力怪兽中选出的1只按效果破坏
			Duel.Destroy(sg,REASON_EFFECT)
		-- 若攻击力最低的怪兽只有1只，则直接将其按效果破坏
		else Duel.Destroy(tg,REASON_EFFECT) end
	end
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 这张卡的攻击力下降800。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-800)
		-- 【真缺陷/YGO401】仅作用于自身且持续存在的攻守变化效果未在 SetReset 中包含 RESET_DISABLE（RESETS_STANDARD=0x1fe0000 不含 RESET_DISABLE=0x00010000）；按官方 OCG FAQ 18191，自身被无限泡影/效果遮蒙者等无效后攻击力变化应消失且临时无效结束不会恢复。据 ocgcore effect.cpp:76 与 630-639、field.cpp:2066，缺少 RESET_DISABLE 时临时无效解除后降攻效果未被移除会错误回弹（再次下降800），应改为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
	end
end
