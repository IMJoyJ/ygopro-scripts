--A・O・G リターンゼロ
-- 效果：
-- 暗属性调整＋调整以外的怪兽1只以上
-- ①：对方把怪兽的效果发动时，把属性和那只怪兽相同的1只怪兽从自己墓地除外才能发动（这个回合，不能为这个卡名的这个效果发动而把相同属性的怪兽除外）。那个发动无效并破坏。
-- ②：1回合1次，以自己的墓地·除外状态的最多6只「次世代」怪兽为对象才能发动（相同属性最多1只）。那些怪兽回到卡组。那之后，可以把最多有那个数量的魔法与陷阱区域的卡破坏。
local s,id,o=GetID()
-- 注册「次世代兵器 还零」的同调召唤手续、苏生限制以及①②两个效果
function s.initial_effect(c)
	-- 定义同调召唤手续：暗属性调整1只＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_DARK),aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：对方把怪兽的效果发动时，把属性和那只怪兽相同的1只怪兽从自己墓地除外才能发动（这个回合，不能为这个卡名的这个效果发动而把相同属性的怪兽除外）。那个发动无效并破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动无效"
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(s.ngcon)
	e1:SetCost(s.ngcost)
	e1:SetTarget(s.ngtg)
	e1:SetOperation(s.ngop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，以自己的墓地·除外状态的最多6只「次世代」怪兽为对象才能发动（相同属性最多1只）。那些怪兽回到卡组。那之后，可以把最多有那个数量的魔法与陷阱区域的卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
end
-- ①效果的cost过滤条件：可以作为cost除外且与指定属性相同的怪兽
function s.cfilter(c,att)
	return c:IsAbleToRemoveAsCost() and c:IsAttribute(att)
end
-- ①效果的发动条件：对方发动了怪兽效果、自身未被战破确定且该连锁的发动可以被无效
function s.ngcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定对方玩家发动怪兽效果、本卡未处于战斗破坏确定状态且该连锁可被无效
	return rp==1-tp and re:IsActiveType(TYPE_MONSTER) and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainNegatable(ev)
end
-- ①效果的发动cost：从自己墓地除外1只与对方发动效果怪兽属性相同的怪兽，并施加本回合禁止再为同名卡效果除外该属性的限制
function s.ngcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local att=re:GetHandler():GetAttribute()
	-- 检查自己墓地是否存在属性相同且可作为cost除外的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,nil,att) end
	-- 提示玩家选择要除外的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1只符合属性条件的怪兽
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_GRAVE,0,1,1,nil,att)
	e:SetLabel(g:GetFirst():GetAttribute())
	-- 将选中的怪兽以表侧表示除外作为cost
	Duel.Remove(g,POS_FACEUP,REASON_COST)
	-- （这个回合，不能为这个卡名的这个效果发动而把相同属性的怪兽除外）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_REMOVE)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.rmlimit)
	e1:SetLabel(e:GetLabel())
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己玩家注册本回合内生效的除外限制效果
	Duel.RegisterEffect(e1,tp)
end
-- ①效果的发动处理前设置：声明无效对方效果发动，并在目标可破坏且仍相关联时声明破坏
function s.ngtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 声明本次效果将无效该连锁的发动
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 声明本次效果将破坏该连锁对应的卡
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ①效果的处理：无效对方的怪兽效果发动，若其仍与原连锁相关联则将其破坏
function s.ngop(e,tp,eg,ep,ev,re,r,rp)
	-- 若成功无效该连锁的发动，且发动效果的卡仍与该效果相关联
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 以效果破坏该发动效果的怪兽
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
-- 本回合的除外限制判定：禁止为「次世代兵器 还零」的怪兽效果发动而作为cost除外相同属性的卡
function s.rmlimit(e,c,tp,r,re)
	return c:IsAttribute(e:GetLabel()) and re and re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsCode(id) and r==REASON_COST
end
-- ②效果的对象过滤条件：表侧表示、可返回卡组的「次世代」怪兽
function s.tdfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x2) and c:IsAbleToDeck() and c:IsFaceup()
end
-- ②效果破坏过滤条件：位于魔法与陷阱区域（序号0-4，不含场地区域）的卡
function s.desfilter(c)
	return c:GetSequence()<5
end
-- ②效果的取对象及发动前处理：从自己墓地·除外状态选择最多6只不同属性的「次世代」怪兽作为对象（脚本缺陷：第79行改用Duel.GetMatchingGroup且未校验IsCanBeEffectTarget，会绕过对象抗性）
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.tdfilter(chkc) end
	-- 检查自己墓地或除外状态是否存在至少1只可作为对象的「次世代」怪兽
	if chk==0 then return Duel.IsExistingTarget(s.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 获取自己墓地及除外状态中满足s.tdfilter条件的怪兽组（未排除不能成为效果对象的卡，存在YGO304缺陷）
	local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	-- 提示玩家选择要返回卡组的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 按属性各最多1只（aux.dabcheck）的规则选择1至6只怪兽
	local sg=g:SelectSubGroup(tp,aux.dabcheck,false,1,6)
	-- 将选中的怪兽组设为连锁对象（真实缺陷YGO304：虽chk==0调用了IsExistingTarget，但实际候选组由Duel.GetMatchingGroup取得且s.tdfilter未检查IsCanBeEffectTarget(e)，会导致具有对象抗性的怪兽仍被选中成为对象，应补上IsCanBeEffectTarget(e)校验）
	Duel.SetTargetCard(sg)
	-- 声明本次效果将选中的对象怪兽返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,sg,sg:GetCount(),0,0)
end
-- ②效果的处理：将仍相关联的对象怪兽洗回卡组，那之后可选择破坏最多有该数量的魔法与陷阱区域的卡
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前仍与连锁相关联的对象卡片组
	local tg=Duel.GetTargetsRelateToChain()
	if #tg==0 then return end
	-- 将对象怪兽洗回各自持有者的卡组
	Duel.SendtoDeck(tg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	-- 获取上一步实际返回卡组的卡片组
	local g=Duel.GetOperatedGroup()
	local ct=g:GetCount()
	-- 获取双方魔法与陷阱区域（不含场地区域）的所有卡
	local dg=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_SZONE,LOCATION_SZONE,nil)
	-- 若至少有1只怪兽回到卡组且场上存在可破坏的魔陷卡，询问玩家是否进行破坏
	if ct>0 and dg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否破坏魔法·陷阱区域的卡？"
		-- 中断当前处理使回卡组与随后的破坏视为不同时处理
		Duel.BreakEffect()
		-- 提示玩家选择要破坏的魔法与陷阱区域的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		local sg2=dg:Select(tp,1,ct,nil)
		-- 向双方显示玩家选定要破坏的卡
		Duel.HintSelection(sg2)
		-- 以效果破坏选定的魔法与陷阱区域的卡
		Duel.Destroy(sg2,REASON_EFFECT)
	end
end
