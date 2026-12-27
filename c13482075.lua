--ヴェンデット・キマイラ
-- 效果：
-- 「复仇死者」仪式魔法卡降临。这个卡名的①②的效果1回合各能使用1次。
-- ①：要让场上的卡破坏的魔法·陷阱·怪兽的效果发动时，从自己墓地把1只不死族怪兽除外才能发动。那个发动无效并破坏。
-- ②：这张卡为仪式召唤而被解放或者除外的场合发动。对方场上的全部怪兽的攻击力·守备力下降500。
function c13482075.initial_effect(c)
	c:EnableReviveLimit()
	-- 「复仇死者」仪式魔法卡降临。①：要让场上的卡破坏的魔法·陷阱·怪兽的效果发动时，从自己墓地把1只不死族怪兽除外才能发动。那个发动无效并破坏。（这个卡名的①②的效果1回合各能使用1次。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(13482075,0))
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,13482075)
	e1:SetCondition(c13482075.condition)
	e1:SetCost(c13482075.cost)
	e1:SetTarget(c13482075.target)
	e1:SetOperation(c13482075.operation)
	c:RegisterEffect(e1)
	-- ②：这张卡为仪式召唤而被解放或者除外的场合发动。对方场上的全部怪兽的攻击力·守备力下降500。（注意：本段第22行误写成e1:SetDescription，覆盖了e1描述且导致e2/e3缺失自身描述，详见id 3）
	local e2=Effect.CreateEffect(c)
	-- 【真实脚本缺陷 YGO324】复制粘贴漏改变量名！e1已于第20行注册完毕，此处本应配置新创建的e2:SetDescription(aux.Stringid(13482075,1))，却误写为e1:SetDescription(...)。实战影响：①效果e1的描述文本被错误覆盖成②效果的文本，②效果e2（及克隆的e3）则丢失了自身的描述提示。应改为e2:SetDescription(aux.Stringid(13482075,1))
	e1:SetDescription(aux.Stringid(13482075,1))
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_RELEASE)
	e2:SetCountLimit(1,13482076)
	e2:SetCondition(c13482075.atkcon)
	e2:SetOperation(c13482075.atkop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_REMOVE)
	c:RegisterEffect(e3)
end
-- 定义condition条件函数：确认本卡未处于战斗破坏状态、连锁ev的发动可被无效，排除特定的反制魔法·陷阱连锁情形，并检查连锁ev是否要破坏场上的卡
function c13482075.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 若本卡已确定被战斗破坏（STATUS_BATTLE_DESTROYED）或连锁ev的发动无法被无效，则返回false
	if e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) or not Duel.IsChainNegatable(ev) then return false end
	if re:IsHasCategory(CATEGORY_NEGATE)
		-- 若被连锁效果re具有CATEGORY_NEGATE且前一个连锁（ev-1）是魔陷的卡片发动（EFFECT_TYPE_ACTIVATE），则返回false（避免规则上对未结算发动的卡片误判破坏场上卡）
		and Duel.GetChainInfo(ev-1,CHAININFO_TRIGGERING_EFFECT):IsHasType(EFFECT_TYPE_ACTIVATE) then return false end
	-- 获取连锁ev关于CATEGORY_DESTROY的操作信息（是否存在ex、涉及卡片组tg、数量tc）
	local ex,tg,tc=Duel.GetOperationInfo(ev,CATEGORY_DESTROY)
	return ex and tg~=nil and tc+tg:FilterCount(Card.IsOnField,nil)-tg:GetCount()>0
end
-- 定义cfilter过滤器：筛选种族为不死族（RACE_ZOMBIE）且可作为代价除外的卡
function c13482075.cfilter(c)
	return c:IsRace(RACE_ZOMBIE) and c:IsAbleToRemoveAsCost()
end
-- 定义cost代价函数：检查并从自己墓地选择1只不死族怪兽表侧除外作为发动代价
function c13482075.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己墓地存在至少1只符合cfilter条件的不死族怪兽可供除外
	if chk==0 then return Duel.IsExistingMatchingCard(c13482075.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向玩家tp发送选择提示“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家tp从自己墓地选择1只不死族怪兽作为发动代价并存入g
	local g=Duel.SelectMatchingCard(tp,c13482075.cfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的不死族怪兽g以表侧表示（POS_FACEUP）作为代价（REASON_COST）除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 定义target目标函数：无额外发动条件，设置无效发动（CATEGORY_NEGATE）以及在来源卡可破坏且与连锁关联时的破坏（CATEGORY_DESTROY）操作信息
function c13482075.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置本次连锁的操作信息为使触发连锁eg的发动无效（CATEGORY_NEGATE）
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置本次连锁的操作信息为破坏触发连锁的来源卡eg（CATEGORY_DESTROY）
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 定义operation效果处理函数：使连锁ev的发动无效，若成功且来源卡仍与该效果re关联，则将其破坏
function c13482075.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 执行Duel.NegateActivation(ev)使连锁ev的发动无效，若成功且来源卡仍与效果re关联则进入破坏分支
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 以效果原因（REASON_EFFECT）破坏来源卡组eg
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
-- 定义atkcon条件函数：检查本卡此次被解放或除外的原因是否包含仪式召唤（REASON_RITUAL）
function c13482075.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_RITUAL)
end
-- 定义atkop效果处理函数：取得对方怪兽区全部表侧表示怪兽，逐一赋予永久（直至离场/重置）的攻击力·守备力各下降500的单体效果
function c13482075.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 取得对方怪兽区全部表侧表示怪兽组g
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
	-- 使用aux.Next迭代器遍历对方表侧表示怪兽组g中的每只怪兽tc
	for tc in aux.Next(g) do
		-- 对方场上的全部怪兽的攻击力下降500（随后克隆为e2使守备力也下降500，在场上表侧存在期间持续生效，随标准事件重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e1:SetValue(-500)
		e1:SetRange(LOCATION_MZONE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		tc:RegisterEffect(e2)
	end
end
