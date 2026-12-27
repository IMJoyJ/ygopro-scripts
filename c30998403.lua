--DDD天空王ゼウス・ラグナロク
-- 效果：
-- 「DD」怪兽2只以上
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：以自己场上1张「DD」卡或「契约书」卡为对象才能发动。那张卡破坏。这个回合，自己在通常的灵摆召唤外加上只有1次，自己主要阶段可以把「DD」怪兽灵摆召唤。
-- ②：对方把手卡的怪兽的效果发动时，从自己墓地把1只「DD」怪兽和1张「契约书」卡除外才能发动。那个发动无效。
local s,id,o=GetID()
-- 初始化卡片效果：注册连接召唤手续、苏生限制以及①②两个效果
function s.initial_effect(c)
	-- 设置连接召唤条件：「DD」怪兽2只以上
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkSetCard,0xaf),2)
	c:EnableReviveLimit()
	-- ①：以自己场上1张「DD」卡或「契约书」卡为对象才能发动。那张卡破坏。这个回合，自己在通常的灵摆召唤外加上只有1次，自己主要阶段可以把「DD」怪兽灵摆召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"破坏并获得额外灵摆"
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：对方把手卡的怪兽的效果发动时，从自己墓地把1只「DD」怪兽和1张「契约书」卡除外才能发动。那个发动无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"发动无效"
	e2:SetCategory(CATEGORY_NEGATE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.negcon)
	e2:SetCost(s.negcost)
	e2:SetTarget(s.negtg)
	e2:SetOperation(s.negop)
	c:RegisterEffect(e2)
end
-- 定义①效果的过滤条件：表侧表示的「DD」卡或「契约书」卡
function s.desfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xaf,0xae)
end
-- ①效果的目标选择函数：检查本回合尚未获得过该额外灵摆召唤并存在可破坏的对象，然后选择自己场上1张符合条件的卡并登记破坏信息。【缺陷提示(YGO304)：chkc缺少chkc:IsControler(tp)限定，详见第38行】
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验缺少单侧控制者限定（如chkc:IsControler(tp)），与卡文「以自己场上1张『DD』卡或『契约书』卡为对象」及第39行Duel.IsExistingTarget的单侧限定矛盾。若对手发动转移/改变对象的效果，可能错误允许将对象转移到对方场上的「DD」或「契约书」卡。应改为：if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and s.desfilter(chkc) end
	if chkc then return chkc:IsOnField() and s.desfilter(chkc) end
	-- 发动条件检查：确认本回合玩家尚未适用过此卡的额外灵摆召唤Flag，且自己场上存在可成为对象的「DD」或「契约书」卡
	if chk==0 then return Duel.GetFlagEffect(tp,id)==0 and Duel.IsExistingTarget(s.desfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 向自己弹出提示信息：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家选择自己场上1张符合过滤条件的卡并设为本连锁的对象
	local g=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 登记破坏操作信息：预计破坏选中的1张对象卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ①效果的处理函数：破坏仍与连锁有联系的对象卡，并在本回合首次适用时给予自己1次「DD」怪兽的额外灵摆召唤机会
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本连锁的第一个对象卡
	local tc=Duel.GetFirstTarget()
	-- 若该对象卡仍与本连锁有联系，则以效果原因将其破坏
	if tc:IsRelateToChain() then Duel.Destroy(tc,REASON_EFFECT) end
	-- 检查玩家本回合是否尚未获得过该卡给予的额外灵摆召唤机会
	if Duel.GetFlagEffect(tp,id)==0 then
		-- 这个回合，自己在通常的灵摆召唤外加上只有1次，自己主要阶段可以把「DD」怪兽灵摆召唤。
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,2))  --"使用「DDD 天空王 宙斯末日神」的效果灵摆召唤"
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_EXTRA_PENDULUM_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		e1:SetCountLimit(1,id+o)
		e1:SetValue(s.pendvalue)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 向玩家注册全局的额外灵摆召唤效果
		Duel.RegisterEffect(e1,tp)
		-- 为玩家注册本回合生效的Flag，防止同回合重复叠加该额外灵摆召唤
		Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
	end
end
-- 限定该额外灵摆召唤只能用于「DD」怪兽
function s.pendvalue(e,c)
	return c:IsSetCard(0xaf)
end
-- ②效果的发动条件：对方在手卡发动怪兽效果且该连锁的发动可以被无效
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取正在连锁的那个效果的发动位置
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	-- 确认发动玩家是对方、发动位置为手卡、发动效果为怪兽效果，且该连锁发动可被无效
	return ep==1-tp and loc==LOCATION_HAND and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
end
-- 定义②效果除外代价的初筛条件：可作为代价除外的「DD」怪兽或「契约书」卡
function s.rmfilter(c)
	return c:IsAbleToRemoveAsCost() and
		(c:IsSetCard(0xaf) and c:IsType(TYPE_MONSTER) or c:IsSetCard(0xae))
end
-- 定义代价子组条件1：可作为代价除外的「DD」怪兽
function s.cfilter1(c)
	return c:IsSetCard(0xaf) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
-- 定义代价子组条件2：可作为代价除外的「契约书」卡
function s.cfilter2(c)
	return c:IsSetCard(0xae) and c:IsAbleToRemoveAsCost()
end
-- ②效果的代价函数：从自己墓地选择1只「DD」怪兽和1张「契约书」卡各1张除外
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己墓地满足初筛条件的所有卡片组
	local rg=Duel.GetMatchingGroup(s.rmfilter,tp,LOCATION_GRAVE,0,nil)
	-- 检查墓地中是否存在至少一组由1只「DD」怪兽和1张「契约书」卡组成的2张组合
	if chk==0 then return rg:CheckSubGroup(aux.gffcheck,2,2,s.cfilter1,nil,s.cfilter2,nil) end
	-- 向自己弹出提示信息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从候选卡片组中让玩家选择1只「DD」怪兽和1张「契约书」卡
	local g=rg:SelectSubGroup(tp,aux.gffcheck,false,2,2,s.cfilter1,nil,s.cfilter2,nil)
	-- 将选中的2张卡以表侧表示除外作为发动代价
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ②效果的目标函数：无额外取对象条件，登记发动无效的操作信息
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记发动无效的操作信息：预计使触发连锁的那张卡的发动无效
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- ②效果的处理函数：使对应连锁的发动无效
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 使对方在手卡发动的怪兽效果的发动无效
	Duel.NegateActivation(ev)
end
