--シューティング・スター・ドラゴン
-- 效果：
-- 同调怪兽调整＋「星尘龙」
-- ①：1回合1次，可以发动。从自己卡组上面翻开5张并回到卡组。这个回合这张卡可以作出最多有所翻开之中的调整数量的攻击。
-- ②：1回合1次，要让场上的卡破坏的效果的发动时才能发动。那个效果无效并破坏。
-- ③：1回合1次，对方的攻击宣言时以攻击怪兽为对象才能发动。场上的这张卡除外，那次攻击无效。
-- ④：这个③的效果除外的回合的结束阶段发动。这张卡特殊召唤。
function c24696097.initial_effect(c)
	-- 声明流星龙的指定同调素材卡名「星尘龙」(44508094)
	aux.AddMaterialCodeList(c,44508094)
	-- 设定同调召唤手续：同调怪兽调整1只＋「星尘龙」1只
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsSynchroType,TYPE_SYNCHRO),aux.FilterBoolFunction(Card.IsCode,44508094),1,1)
	c:EnableReviveLimit()
	-- ①：1回合1次，可以发动。从自己卡组上面翻开5张并回到卡组。这个回合这张卡可以作出最多有所翻开之中的调整数量的攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(24696097,0))  --"多重攻击"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c24696097.mtcon)
	e1:SetOperation(c24696097.mtop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，要让场上的卡破坏的效果的发动时才能发动。那个效果无效并破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(24696097,1))  --"把卡破坏的效果无效并破坏"
	e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c24696097.discon)
	e2:SetTarget(c24696097.distg)
	e2:SetOperation(c24696097.disop)
	c:RegisterEffect(e2)
	-- ③：1回合1次，对方的攻击宣言时以攻击怪兽为对象才能发动。场上的这张卡除外，那次攻击无效。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(24696097,2))  --"无效攻击"
	e3:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c24696097.dacon)
	e3:SetTarget(c24696097.datg)
	e3:SetOperation(c24696097.daop)
	c:RegisterEffect(e3)
	-- ④：这个③的效果除外的回合的结束阶段发动。这张卡特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(24696097,3))  --"特殊召唤"
	e4:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_FIELD)
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetRange(LOCATION_REMOVED)
	e4:SetCountLimit(1)
	e4:SetCondition(c24696097.sumcon)
	e4:SetTarget(c24696097.sumtg)
	e4:SetOperation(c24696097.sumop)
	c:RegisterEffect(e4)
end
c24696097.material_type=TYPE_SYNCHRO
-- ①效果的发动条件函数：检查能否进入战斗阶段以及卡组是否至少有5张卡
function c24696097.mtcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认回合玩家能进入战斗阶段且自己卡组数量大于等于5
	return Duel.IsAbleToEnterBP() and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=5
end
-- ①效果的结算函数：翻开卡组顶5张统计调整数量并洗回，随后付与对应攻击次数或不能攻击限制
function c24696097.mtop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自己卡组最上面的5张卡
	Duel.ConfirmDecktop(tp,5)
	-- 获取自己卡组最上面的5张卡作为卡片组
	local g=Duel.GetDecktopGroup(tp,5)
	local ct=g:FilterCount(Card.IsType,nil,TYPE_TUNER)
	-- 洗切自己卡组（将翻开的卡洗回卡组）
	Duel.ShuffleDeck(tp)
	if ct>1 then
		-- 若翻出的调整大于1只，赋予直到回合结束时增加ct-1次额外攻击（合计最多ct次攻击）的效果
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(ct-1)
		c:RegisterEffect(e1)
	elseif ct==0 then
		-- 若翻出的调整为0只，赋予直到回合结束时这张卡不能攻击的效果
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_CANNOT_ATTACK)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
	end
end
-- ②效果的发动条件函数：检查自身状态、连锁可否被无效以及是否为破坏场上卡的效果（存在YGO347缺陷）
function c24696097.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷/YGO347】discon调用Duel.IsChainNegatable(ev)检查发动可否被无效(EFFECT_CANNOT_INACTIVATE)，但disop实际执行的是Duel.NegateEffect(ev)使效果无效(EFFECT_CANNOT_DISEFFECT)。两者检查的免疫旗标不一致：面对「发动不能无效」的效果会错误禁止发动，面对「效果不能无效」的效果会错误允许发动后无效失败。按卡文「那个效果无效并破坏」应改用Duel.IsChainDisablable(ev)
	if e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) or not Duel.IsChainNegatable(ev) then return false end
	if re:IsHasCategory(CATEGORY_NEGATE)
		-- 排除针对魔法·陷阱卡发动进行无效并破坏的连锁，避免错判
		and Duel.GetChainInfo(ev-1,CHAININFO_TRIGGERING_EFFECT):IsHasType(EFFECT_TYPE_ACTIVATE) then return false end
	-- 获取连锁ev关于破坏类别的操作信息以判断是否包含破坏场上的卡
	local ex,tg,tc=Duel.GetOperationInfo(ev,CATEGORY_DESTROY)
	return ex and tg~=nil and tc+tg:FilterCount(Card.IsOnField,nil)-tg:GetCount()>0
end
-- ②效果的目标与操作信息设置函数
function c24696097.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记操作信息：无效目标连锁的效果
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 登记操作信息：破坏目标连锁发动的卡片
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ②效果的结算函数：无效目标连锁的效果并破坏该卡
function c24696097.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试使连锁ev的效果无效，若成功且发动源卡仍与该效果相关联则进入破坏分支
	if Duel.NegateEffect(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 将触发连锁ev的卡片以效果理由破坏
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
-- ③效果的发动条件函数：检查攻击宣言者是否为对方怪兽
function c24696097.dacon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认当前攻击怪兽的控制者不是发动玩家
	return Duel.GetAttacker():GetControler()~=tp
end
-- ③效果的取对象与操作信息设置函数
function c24696097.datg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验：仅允许转移至当前攻击怪兽
	if chkc then return chkc==Duel.GetAttacker() end
	-- 发动前检查自身是否可除外、攻击怪兽是否可成为对象且自身未在连锁中
	if chk==0 then return e:GetHandler():IsAbleToRemove() and Duel.GetAttacker():IsCanBeEffectTarget(e)
		and not e:GetHandler():IsStatus(STATUS_CHAINING) end
	-- 将当前攻击怪兽设置为本连锁的对象
	Duel.SetTargetCard(Duel.GetAttacker())
	-- 登记操作信息：将场上的这张卡除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,0,0)
end
-- ③效果的结算函数：将自身除外并无效那次攻击，同时标记回合结束阶段特召（存在YGO402缺陷）
function c24696097.daop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【脚本缺陷/YGO402】e3的Operation调用Duel.Remove将自身除外（datg也已SetOperationInfo登记CATEGORY_REMOVE），但e3未调用SetCategory(CATEGORY_REMOVE)，导致依赖IsHasCategory(CATEGORY_REMOVE)的卡片效果无法正确识别该除外效果
	if c:IsRelateToEffect(e) and Duel.Remove(c,POS_FACEUP,REASON_EFFECT)~=0 then
		-- 无效此次对方怪兽的攻击
		Duel.NegateAttack()
		c:RegisterFlagEffect(24696097,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,0)
	end
end
-- ④效果的发动条件函数：检查自身是否带有本回合③效果除外时注册的Flag标记
function c24696097.sumcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(24696097)>0
end
-- ④效果的目标与操作信息设置函数
function c24696097.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记操作信息：将除外的这张卡特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ④效果的结算函数：将仍与效果相关联的自身特殊召唤回场上
function c24696097.sumop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示特殊召唤到发动玩家场上
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
