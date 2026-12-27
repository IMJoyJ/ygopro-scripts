--鋼鉄の魔導騎士－ギルティギア・フリード
-- 效果：
-- 属性不同的战士族怪兽×2
-- ①：1回合1次，这张卡为对象的魔法·陷阱·怪兽的效果发动时才能发动。那个效果无效，选场上1张卡破坏。
-- ②：只用场上的怪兽为素材作融合召唤的这张卡在同1次的战斗阶段中可以作2次攻击。
-- ③：1回合1次，这张卡和对方怪兽进行战斗的伤害计算时，从自己墓地把1张魔法卡除外才能发动。这张卡的攻击力直到回合结束时上升这张卡的守备力一半数值。
function c49161188.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加融合召唤手续：以2只属性不同的战士族怪兽作为融合素材（允许使用融合替代素材）。
	aux.AddFusionProcFunRep(c,c49161188.ffilter,2,true)
	-- ①：1回合1次，这张卡为对象的魔法·陷阱·怪兽的效果发动时才能发动。那个效果无效，选场上1张卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(49161188,0))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c49161188.discon)
	e1:SetTarget(c49161188.distg)
	e1:SetOperation(c49161188.disop)
	c:RegisterEffect(e1)
	-- 注册素材检查效果 e2：在融合召唤时检测是否所有融合素材都在怪兽区（即场上），并将结果记录到 e2 的 Label（1=全是场上怪兽，0=否）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_MATERIAL_CHECK)
	e2:SetValue(c49161188.matcheck)
	c:RegisterEffect(e2)
	-- ②：只用场上的怪兽为素材作融合召唤的这张卡在同1次的战斗阶段中可以作2次攻击。【真实脚本缺陷 YGO302】e3 为单卡永续效果（EFFECT_TYPE_SINGLE）且调用了 SetRange(LOCATION_MZONE)，但未设置 EFFECT_FLAG_SINGLE_RANGE；根据 ocgcore 的 effect::is_available 实现，未带 EFFECT_FLAG_SINGLE_RANGE 时 SetRange 限制以及相应的表侧/生效状态检查均不会生效，应补全 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_EXTRA_ATTACK)
	-- 设置单卡永续效果 e3 的生效范围为怪兽区。【真实脚本缺陷 YGO302】EFFECT_TYPE_SINGLE 效果在未设置 EFFECT_FLAG_SINGLE_RANGE 标志时，ocgcore（effect.cpp:64-68）会跳过 in_range(phandler) 及 STATUS_EFFECT_ENABLED/表侧表示检查，导致该 SetRange(LOCATION_MZONE) 完全无效。正确做法是补充 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)。
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(1)
	e3:SetLabelObject(e2)
	e3:SetCondition(c49161188.xacon)
	c:RegisterEffect(e3)
	-- ③：1回合1次，这张卡和对方怪兽进行战斗的伤害计算时，从自己墓地把1张魔法卡除外才能发动。这张卡的攻击力直到回合结束时上升这张卡的守备力一半数值。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(49161188,1))
	e4:SetCategory(CATEGORY_ATKCHANGE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(c49161188.atkcon)
	e4:SetCost(c49161188.atkcost)
	e4:SetOperation(c49161188.atkop)
	c:RegisterEffect(e4)
end
-- 融合素材过滤函数：要求素材为战士族怪兽，且与已选其他素材的融合属性不同。
function c49161188.ffilter(c,fc,sub,mg,sg)
	return c:IsRace(RACE_WARRIOR) and (not sg or not sg:IsExists(Card.IsFusionAttribute,1,c,c:GetFusionAttribute()))
end
-- ①效果的发动条件函数：自身未确定战破、连锁效果取对象且对象包含自身、且该连锁可以被无效。
function c49161188.discon(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取连锁 ev 的对象卡片组。
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 检查对象卡片组存在且包含这张卡，同时确认该连锁效果可以被无效。
	return tg and tg:IsContains(e:GetHandler()) and Duel.IsChainDisablable(ev)
end
-- ①效果的目标函数：登记使连锁效果无效及破坏场上1张卡的操作信息。
function c49161188.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记当前连锁的操作信息为无效引发连锁的那个效果。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	-- 获取双方场上的全部卡，用于登记破坏操作信息。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 登记当前连锁的操作信息为破坏场上1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ①效果的处理函数：若成功使对方效果无效，则不取对象选择场上1张卡破坏。
function c49161188.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁 ev 的效果无效，若无效成功则继续执行破坏处理。
	if Duel.NegateEffect(ev) then
		-- 从双方场上选择1张卡（不取对象）。
		local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if g:GetCount()>0 then
			-- 为选中的卡显示动画提示。
			Duel.HintSelection(g)
			-- 将选中的卡以效果破坏。
			Duel.Destroy(g,REASON_EFFECT)
		end
	end
end
-- 素材检查函数：遍历本次融合召唤使用的全部素材，若全部处于怪兽区则将 Label 设为1，否则设为0。
function c49161188.matcheck(e,c)
	local g=c:GetMaterial()
	local res=true
	local tc=g:GetFirst()
	while tc do
		res=res and tc:IsLocation(LOCATION_MZONE)
		tc=g:GetNext()
	end
	if res then
		e:SetLabel(1)
	else
		e:SetLabel(0)
	end
end
-- ②效果的适用条件函数：这张卡是融合召唤出场的，且融合素材检查结果 e2 的 Label 为1（仅使用场上怪兽）。
function c49161188.xacon(e)
	local flag=e:GetLabelObject():GetLabel()
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION) and flag==1
end
-- ③效果的发动条件函数：战斗对象为对方怪兽且这张卡的守备力大于0。
function c49161188.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	return bc and bc:IsControler(1-tp) and c:GetDefense()>0
end
-- ③效果的代价筛选函数：筛选自己墓地中可作为代价除外的魔法卡。
function c49161188.atkfilter(c)
	return c:IsType(TYPE_SPELL) and c:IsAbleToRemoveAsCost()
end
-- ③效果的发动代价函数：从自己墓地选择1张魔法卡表侧除外。
function c49161188.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己墓地存在至少1张可作为代价除外的魔法卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c49161188.atkfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己发送选择提示信息：“请选择要除外的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1张可作为代价除外的魔法卡。
	local g=Duel.SelectMatchingCard(tp,c49161188.atkfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的魔法卡以表侧表示除外作为发动代价。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ③效果的处理函数：若这张卡仍与战斗关联且为表侧表示，则使其攻击力直到回合结束时上升当前守备力一半的数值。
function c49161188.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToBattle() and c:IsFaceup() then
		-- 为自身注册单卡效果：攻击力上升自身当前守备力的一半，在回合结束、离场或效果被无效时重置。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		e1:SetValue(c:GetDefense()/2)
		c:RegisterEffect(e1)
	end
end
