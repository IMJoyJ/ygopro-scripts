--ヴェルズ・カイトス
-- 效果：
-- 把这张卡解放发动。选择对方场上存在的1张魔法·陷阱卡破坏。
function c40921545.initial_effect(c)
	-- 把这张卡解放发动。选择对方场上存在的1张魔法·陷阱卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(40921545,0))  --"魔陷破坏"
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c40921545.cost)
	e1:SetTarget(c40921545.target)
	e1:SetOperation(c40921545.operation)
	c:RegisterEffect(e1)
end
-- 发动代价（Cost）函数：检查自身是否可被解放，发动时将自身作为代价解放。
function c40921545.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 以代价原因（REASON_COST）将自身（e:GetHandler()）解放。
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 过滤函数：筛选出魔法卡或陷阱卡（TYPE_SPELL+TYPE_TRAP）。
function c40921545.filter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 目标选择与合法性检查函数；【脚本缺陷 YGO304】chkc分支仅判断 Location==SZONE，缺少 chkc:IsControler(1-tp) 与 filter 校验，且区域与下方 LOCATION_ONFIELD 不一致。
function c40921545.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷 YGO304】对象转移校验 `if chkc then return chkc:IsLocation(LOCATION_SZONE) end` 缺少单侧控制者限定（chkc:IsControler(1-tp)），且漏掉了 c40921545.filter(chkc) 的魔法·陷阱类型校验，同时与下方 IsExistingTarget 使用的 LOCATION_ONFIELD 范围不一致。实际影响：在对象转移等场景下，可能错误地允许转移到自己场上的卡或非魔陷卡。正确做法应与发动检查对齐，例如 `if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and c40921545.filter(chkc) end`。
	if chkc then return chkc:IsLocation(LOCATION_SZONE) end
	-- 发动前检查：确认对方场上（LOCATION_ONFIELD）至少存在1张可成为对象的魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingTarget(c40921545.filter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向自己（tp）发送选择提示：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从对方场上选择1张魔法·陷阱卡作为本效果的破坏对象。
	local g=Duel.SelectTarget(tp,c40921545.filter,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置操作信息：本次连锁将破坏目标卡片组g中的1张卡（CATEGORY_DESTROY）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 效果处理函数：获取目标卡，若其仍与本效果关联则将其破坏。
function c40921545.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的唯一目标卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因（REASON_EFFECT）将目标卡破坏送去墓地。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
