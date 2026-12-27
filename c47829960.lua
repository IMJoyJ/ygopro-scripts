--カオスライダー グスタフ
-- 效果：
-- 从自己墓地里除外至多2张魔法卡。以此效果每除外1张卡，这张卡的攻击力就上升300点直到对方回合结束。此效果1回合只能使用1次。
function c47829960.initial_effect(c)
	-- 从自己墓地里除外至多2张魔法卡。以此效果每除外1张卡，这张卡的攻击力就上升300点直到对方回合结束。此效果1回合只能使用1次。（【静态诊断/真实缺陷 YGO402】：e1 的 SetCategory 仅写了 CATEGORY_ATKCHANGE，遗漏了实际包含的除外效果分类 CATEGORY_REMOVE，应改为 CATEGORY_ATKCHANGE+CATEGORY_REMOVE。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(47829960,0))  --"攻击上升"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c47829960.target)
	e1:SetOperation(c47829960.operation)
	c:RegisterEffect(e1)
end
-- 筛选函数：判定卡片是否为魔法卡且可以被除外
function c47829960.filter(c)
	return c:IsType(TYPE_SPELL) and c:IsAbleToRemove()
end
-- 对象处理函数：检查自己墓地是否存在至少1张可除外的魔法卡，并登记除外操作信息
function c47829960.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查自己墓地是否存在至少1张满足条件的可除外魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c47829960.filter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 设置连锁操作信息：登记将自己墓地1张卡除外（CATEGORY_REMOVE）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
end
-- 效果处理函数：从自己墓地选择1至2张受王谷过滤的魔法卡除外，并按实际除外数量为自身施加持续到对方回合结束的攻击力上升效果
function c47829960.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动方发送选择要除外卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让发动方从自己墓地选择1至2张满足条件且不被王家长眠之谷禁止除外的魔法卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c47829960.filter),tp,LOCATION_GRAVE,0,1,2,nil)
	if #g>0 then
		-- 【静态诊断/真实缺陷 YGO402】：以效果原因将所选魔法卡表侧除外并返回实际除外数量。但所属效果 e1 的 SetCategory 未包含 CATEGORY_REMOVE（仅写了 CATEGORY_ATKCHANGE），与 target 中的 SetOperationInfo(0,CATEGORY_REMOVE,...) 及此处的 Duel.Remove 不一致，会导致依赖 Effect.GetCategory 检测除外分类的效果无法正确识别，应补写 CATEGORY_REMOVE。
		local count=Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
		local c=e:GetHandler()
		if count>0 and c:IsFaceup() and c:IsRelateToEffect(e) then
			-- 以此效果每除外1张卡，这张卡的攻击力就上升300点直到对方回合结束。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(count*300)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END,2)
			c:RegisterEffect(e1)
		end
	end
end
