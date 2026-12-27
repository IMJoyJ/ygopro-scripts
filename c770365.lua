--魔導皇聖 トリス
-- 效果：
-- 魔法师族5星怪兽×2
-- 这张卡的攻击力上升自己场上的超量素材数量×300的数值。此外，1回合1次，把这张卡1个超量素材取除才能发动。把自己卡组洗切。那之后，从卡组上面把5张卡翻开，选最多有那之中的名字带有「魔导书」的卡数量的场上的怪兽破坏。那之后，翻开的卡用喜欢的顺序回到卡组上面。
function c770365.initial_effect(c)
	-- 为这张卡添加超量召唤手续：使用2只魔法师族5星怪兽进行叠放
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_SPELLCASTER),5,2)
	c:EnableReviveLimit()
	-- 这张卡的攻击力上升自己场上的超量素材数量×300的数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(c770365.atkval)
	c:RegisterEffect(e1)
	-- 此外，1回合1次，把这张卡1个超量素材取除才能发动。把自己卡组洗切。那之后，从卡组上面把5张卡翻开，选最多有那之中的名字带有「魔导书」的卡数量的场上的怪兽破坏。那之后，翻开的卡用喜欢的顺序回到卡组上面。【脚本缺陷/YGO402】效果e2漏写e2:SetCategory(CATEGORY_DESTROY)；因破坏取决于翻卡结果，不设SetOperationInfo合理，但缺失SetCategory会导致依赖静态分类的判定无法识别破坏效果
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(770365,0))  --"确认卡组"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCost(c770365.cost)
	e2:SetTarget(c770365.target)
	e2:SetOperation(c770365.operation)
	c:RegisterEffect(e2)
end
-- 定义永续攻击力增益的计算函数，按自己场上的超量素材数×300计算
function c770365.atkval(e,c)
	-- 统计自己场上所有超量素材的总数量并乘以300返回作为攻击力上升值
	return Duel.GetOverlayCount(c:GetControler(),1,0)*300
end
-- 定义发动代价函数：检查并取除这张卡自身1个超量素材
function c770365.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 定义发动对象与前提检查函数：要求自己卡组至少有5张卡
function c770365.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己卡组剩余卡数是否大于等于5
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=5 end
end
-- 定义筛选函数：判定卡片卡名是否带有「魔导书」（0x106e）字段
function c770365.filter(c)
	return c:IsSetCard(0x106e)
end
-- 定义效果处理函数：洗切卡组后中断效果，翻开卡组顶5张卡，按「魔导书」数量选场上的怪兽破坏（有则至少选1只），再中断效果并对翻开的5张卡重新排序放回卡组顶
function c770365.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 洗切自己的卡组
	Duel.ShuffleDeck(tp)
	-- 中断当前效果处理，使洗切卡组与后续翻卡破坏视为不同时进行（符合官方裁定）
	Duel.BreakEffect()
	-- 让双方确认自己卡组最上方的5张卡
	Duel.ConfirmDecktop(tp,5)
	-- 获取自己卡组最上方的5张卡组成卡片组g
	local g=Duel.GetDecktopGroup(tp,5)
	local ct=g:FilterCount(c770365.filter,nil)
	-- 获取场上双方所有怪兽（含自己与对方怪兽区）组成卡片组sg
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if ct>0 and sg:GetCount()>0 then
		-- 提示自己选择要破坏的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		local dg=sg:Select(tp,1,ct,nil)
		-- 对所选将要破坏的怪兽显示选择提示动画
		Duel.HintSelection(dg)
		-- 以效果原因破坏选中的怪兽。【脚本缺陷/YGO402】此处调用Duel.Destroy但效果e2未设置e2:SetCategory(CATEGORY_DESTROY)，漏标破坏分类会导致依赖SetCategory判定的效果或工具无法识别e2包含破坏效果（因翻卡后才确定是否破坏，不设SetOperationInfo合理），应在e2初始化时补写e2:SetCategory(CATEGORY_DESTROY)
		Duel.Destroy(dg,REASON_EFFECT)
		-- 中断当前效果处理，使破坏怪兽与后续重排卡组顶视为不同时进行（符合官方裁定）
		Duel.BreakEffect()
	end
	-- 让自己按喜欢的顺序重新排列卡组最上方的5张卡放回卡组顶
	Duel.SortDecktop(tp,tp,5)
end
