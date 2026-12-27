--魂粉砕
-- 效果：
-- 支付500分，互相选择对方墓地的1张怪兽卡。选择的卡从游戏中除外。这个效果在自己的场上有恶魔族存在的场合才能发动。
function c76297408.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 支付500分，互相选择对方墓地的1张怪兽卡。选择的卡从游戏中除外。这个效果在自己的场上有恶魔族存在的场合才能发动。（注：脚本缺陷，e2漏写SetCategory(CATEGORY_REMOVE)，见第50行）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(76297408,0))  --"除外"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCondition(c76297408.condition)
	e2:SetCost(c76297408.cost)
	e2:SetTarget(c76297408.target)
	e2:SetOperation(c76297408.operation)
	c:RegisterEffect(e2)
end
-- 过滤函数：判定怪兽是否为表侧表示且种族为恶魔族
function c76297408.cfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_FIEND)
end
-- 过滤函数：判定卡片是否为怪兽卡且可以被除外
function c76297408.rfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- 发动条件函数：检查自己场上的恶魔族怪兽条件
function c76297408.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己主要怪兽区（含额外怪兽区）是否存在至少1张表侧表示的恶魔族怪兽
	return Duel.IsExistingMatchingCard(c76297408.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 发动代价函数：检查并支付500基本分
function c76297408.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）玩家tp能否支付500点基本分
	if chk==0 then return Duel.CheckLPCost(tp,500) end
	-- 让玩家tp支付500点基本分
	Duel.PayLPCost(tp,500)
end
-- 对象与信息函数：分别让双方选择对方墓地的1张怪兽卡作为对象，并登记除外操作信息
function c76297408.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动前检查（chk==0）对方墓地是否存在至少1张可成为对象的、可除外的怪兽卡
	if chk==0 then return Duel.IsExistingTarget(c76297408.rfilter,tp,0,LOCATION_GRAVE,1,nil)
		-- 同时检查自己墓地是否存在至少1张可成为对象的、可除外的怪兽卡
		and Duel.IsExistingTarget(c76297408.rfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向玩家tp发送提示消息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家tp从对方墓地选择1张满足条件的怪兽卡作为对象，存入g1
	local g1=Duel.SelectTarget(tp,c76297408.rfilter,tp,0,LOCATION_GRAVE,1,1,nil)
	-- 向对方玩家（1-tp）发送提示消息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让对方玩家从tp墓地（对方视角的对方墓地）选择1张满足条件的怪兽卡作为对象，存入g2
	local g2=Duel.SelectTarget(1-tp,c76297408.rfilter,1-tp,0,LOCATION_GRAVE,1,1,nil)
	g1:Merge(g2)
	-- 登记当前连锁的除外操作信息（CATEGORY_REMOVE），涉及双方墓地的目标卡组g1
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g1,g1:GetCount(),PLAYER_ALL,LOCATION_GRAVE)
end
-- 效果处理函数：获取仍与效果有联系的目标卡并执行除外
function c76297408.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁发动时指定的全部对象卡片组g
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if not g then return end
	g=g:Filter(Card.IsRelateToEffect,nil,e)
	-- 将g中仍与效果有联系的卡以表侧表示按效果除外。（真实脚本缺陷/YGO402：e2的Operation调用了Duel.Remove且target中设置了CATEGORY_REMOVE的OperationInfo，但e2初始化时漏写了e2:SetCategory(CATEGORY_REMOVE)，会导致IsHasCategory(CATEGORY_REMOVE)判定失败，影响依赖效果分类检测的卡片裁定与AI逻辑；应在e2注册时补上e2:SetCategory(CATEGORY_REMOVE)）
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end
