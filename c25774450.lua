--死のマジック・ボックス
-- 效果：
-- ①：以自己以及对方场上的怪兽各1只为对象才能发动。那只对方怪兽破坏。那之后，那只自己怪兽的控制权移给对方。
function c25774450.initial_effect(c)
	-- ①：以自己以及对方场上的怪兽各1只为对象才能发动。那只对方怪兽破坏。那之后，那只自己怪兽的控制权移给对方。（脚本瑕疵[YGO402]：e1的SetCategory仅写了CATEGORY_DESTROY，缺少CATEGORY_CONTROL，应改为CATEGORY_DESTROY+CATEGORY_CONTROL）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c25774450.target)
	e1:SetOperation(c25774450.activate)
	c:RegisterEffect(e1)
end
-- 定义对方怪兽过滤函数：检查该怪兽离开后目标玩家场上是否仍有可用于转移控制权的怪兽区空位
function c25774450.filter(c,tp)
	-- 判断假设卡片c离场后，对方场上是否有至少1个可用于转移控制权的空位
	return Duel.GetMZoneCount(tp,c,tp,LOCATION_REASON_CONTROL)>0
end
-- 定义发动时的对象检查与选择函数（两张卡同时取对象，不支持转对象校验）
function c25774450.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动检查：确认对方场上存在满足空位条件的怪兽可作为破坏对象
	if chk==0 then return Duel.IsExistingTarget(c25774450.filter,tp,0,LOCATION_MZONE,1,nil,1-tp)
		-- 且自己场上存在可转移控制权的怪兽作为转移对象
		and Duel.IsExistingTarget(Card.IsAbleToChangeControler,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示玩家选择要破坏的对方怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从对方场上选择1只符合条件的怪兽作为破坏对象
	local g1=Duel.SelectTarget(tp,c25774450.filter,tp,0,LOCATION_MZONE,1,1,nil,1-tp)
	-- 提示玩家选择要转移控制权的自己怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 从自己场上选择1只可转移控制权的怪兽作为转移对象
	local g2=Duel.SelectTarget(tp,Card.IsAbleToChangeControler,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记破坏类的操作信息及目标卡片
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g1,1,0,0)
	-- 登记控制权转移类的操作信息及目标卡片
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g2,1,0,0)
end
-- 定义卡片发动后的效果处理函数：先破坏对方怪兽，再转移自己怪兽的控制权
function c25774450.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从操作信息中获取破坏目标组
	local ex1,dg=Duel.GetOperationInfo(0,CATEGORY_DESTROY)
	-- 从操作信息中获取控制权转移目标组
	local ex2,cg=Duel.GetOperationInfo(0,CATEGORY_CONTROL)
	local dc=dg:GetFirst()
	local cc=cg:GetFirst()
	-- 若破坏目标仍与本效果保持联系且成功被效果破坏
	if dc:IsRelateToEffect(e) and Duel.Destroy(dc,REASON_EFFECT)~=0 then
		if cc:IsRelateToEffect(e) then
			-- 插入不同时处理断点（破坏与转移控制权视为非同时发生）
			Duel.BreakEffect()
			-- 将目标自己怪兽的控制权移给对方（真实瑕疵[YGO402]：e1仅设置了SetCategory(CATEGORY_DESTROY)，未包含CATEGORY_CONTROL，虽在target中登记了OperationInfo，但依赖Effect.IsHasCategory(CATEGORY_CONTROL)的判定在发动前无法识别控制权转移分类，正确写法应为e1:SetCategory(CATEGORY_DESTROY+CATEGORY_CONTROL)）
			Duel.GetControl(cc,1-tp)
		end
	end
end
