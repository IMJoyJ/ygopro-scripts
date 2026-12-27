--ワーム・ソリッド
-- 效果：
-- 这张卡的守备力上升自己墓地存在的名字带有「异虫」的爬虫类族怪兽数量×100的数值。这张卡被攻击，对方玩家受到战斗伤害的场合，那个伤害步骤结束时把对方场上存在的1张魔法或者陷阱卡破坏。
function c3204467.initial_effect(c)
	-- 这张卡的守备力上升自己墓地存在的名字带有「异虫」的爬虫类族怪兽数量×100的数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_DEFENSE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(c3204467.defval)
	c:RegisterEffect(e1)
	-- 这张卡被攻击，对方玩家受到战斗伤害的场合（实现存在多处严重缺陷：第15行误写e2:SetCode(EFFECT_FLAG_CANNOT_DISABLE)覆盖了EVENT_BATTLE_DAMAGE导致本效果永不触发且不能防无效；第37行regop未检查对方受到战斗伤害ep~=tp）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_BATTLE_DAMAGE)
	-- 【真实缺陷 YGO101/YGO323】将SetProperty误写为SetCode，使用了错域常量EFFECT_FLAG_CANNOT_DISABLE（属EffectFlag而非EffectCode），直接覆盖了第14行设置的EVENT_BATTLE_DAMAGE（ocgcore中SetCode直接赋值peffect->code而不合并）；这导致e2永不触发、无法注册标识效果，且不能实现防无效。应修正为e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。（同时注意第42行descon漏写>0，因Lua中0为真值导致e3反而在任意战斗后都会误触发）
	e2:SetCode(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetOperation(c3204467.regop)
	c:RegisterEffect(e2)
	-- 那个伤害步骤结束时把对方场上存在的1张魔法或者陷阱卡破坏。（注：因第15行e2错用SetCode与第42行descon漏写>0，实际上破坏效果会在任意战斗结束后必发，与卡文严重不符）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(3204467,0))  --"破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_DAMAGE_STEP_END)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCondition(c3204467.descon)
	e3:SetTarget(c3204467.destg)
	e3:SetOperation(c3204467.desop)
	c:RegisterEffect(e3)
end
-- 筛选函数：判断卡片是否属于「异虫」字段（0x3e）且为爬虫类族（注：未显式判断TYPE_MONSTER，通常墓地非怪兽异虫卡无种族故一般无影响）
function c3204467.vfilter(c)
	return c:IsSetCard(0x3e) and c:IsRace(RACE_REPTILE)
end
-- 永续守备力增益数值计算函数：统计控制者墓地中符合vfilter条件的怪兽数量并乘以100
function c3204467.defval(e,c)
	-- 返回自己墓地带有「异虫」字段的爬虫类族卡片数量×100的数值
	return Duel.GetMatchingGroupCount(c3204467.vfilter,c:GetControler(),LOCATION_GRAVE,0,nil)*100
end
-- 战斗伤害时的辅助记录函数：若这张卡是攻击对象则在当前伤害步骤内为自身注册标识效果3204467（注：因e2第15行SetCode误写导致本函数永不会被触发；且漏检了对方受到战斗伤害ep~=tp，即便触发也会在自己受战斗伤害时误注册）
function c3204467.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判定这张卡是否为本次战斗的攻击对象（缺陷：漏判了对方玩家受到战斗伤害的条件，即缺少ep~=tp判定）
	if c==Duel.GetAttackTarget() then
		c:RegisterFlagEffect(3204467,RESET_PHASE+PHASE_DAMAGE,0,1)
	end
end
-- 判断e3是否满足发动条件（存在严重缺陷：GetFlagEffect返回整数0时在Lua中被视为真值，导致即便没有标识效果也无条件通过前半判断）
function c3204467.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查是否拥有标识效果3204467且符合伤害步骤结束条件（严重缺陷：Card.GetFlagEffect在无标识时返回整数0，Lua中0为真，漏写>0会导致本条件退化为仅判断aux.dsercon，与第15行错误叠加后使这张卡在任意战斗后都会误触发破坏效果）
	return e:GetHandler():GetFlagEffect(3204467) and aux.dsercon(e,tp,eg,ep,ev,re,r,rp)
end
-- 筛选函数：判断卡片是否为魔法卡或陷阱卡
function c3204467.desfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- e3发动目标处理函数：强制诱发chk==0直接返回true；发动时选择对方场上1张魔法或陷阱卡作为破坏对象并设置破坏操作信息
function c3204467.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and c3204467.desfilter(chkc) end
	if chk==0 then return true end
	-- 向发动玩家tp发送选择提示，提示内容为「请选择要破坏的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家tp从对方场上选择1张魔法或陷阱卡作为当前连锁的破坏对象
	local g=Duel.SelectTarget(tp,c3204467.desfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的破坏操作信息，预计破坏所选的卡片组g及其数量
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- e3效果处理函数：获取连锁对象卡，若仍与效果保持联系则将其破坏
function c3204467.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第一个对象卡
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 以效果为原因将对象卡破坏
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
