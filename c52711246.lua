--妖神－不知火
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 自己对「妖神-不知火」1回合只能有1次特殊召唤。
-- ①：1回合1次，自己主要阶段才能发动。从自己墓地以及自己场上的表侧表示怪兽之中选1只怪兽除外。那之后，那种类对应的以下效果各能适用。
-- ●不死族：自己场上的全部怪兽的攻击力上升300。
-- ●炎属性：选场上1张魔法·陷阱卡破坏。
-- ●同调：选场上1只怪兽破坏。
function c52711246.initial_effect(c)
	c:SetSPSummonOnce(52711246)
	-- 调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：1回合1次，自己主要阶段才能发动。从自己墓地以及自己场上的表侧表示怪兽之中选1只怪兽除外。那之后，那种类对应的以下效果各能适用。●不死族：自己场上的全部怪兽的攻击力上升300。●炎属性：选场上1张魔法·陷阱卡破坏。●同调：选场上1只怪兽破坏。（注[YGO402]：e1的SetCategory仅写了CATEGORY_REMOVE，未包含CATEGORY_DESTROY及CATEGORY_ATKCHANGE；虽因破坏属不确定分支而不应在SetOperationInfo声明以免误触星尘龙等，但静态分类声明缺失仍可能影响依赖GetCategory的检测）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(52711246,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c52711246.target)
	e1:SetOperation(c52711246.operation)
	c:RegisterEffect(e1)
end
-- 可除外怪兽的过滤函数：判定卡片可以除外、是怪兽，且位于墓地或为场上表侧表示。
function c52711246.filter(c)
	return c:IsAbleToRemove() and c:IsType(TYPE_MONSTER) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end
-- ①效果的发动合法性检查与操作信息设置函数：chk==0时确认自己场上或墓地存在可除外的表侧表示怪兽/墓地怪兽，并设置除外操作信息。
function c52711246.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区或墓地是否存在至少1只满足c52711246.filter条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c52711246.filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) end
	-- 设置操作信息：预计从自己怪兽区或墓地除外1张卡（因破坏属不确定分支，未在此声明CATEGORY_DESTROY，以免误触星尘龙等）。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_MZONE+LOCATION_GRAVE)
end
-- ①效果的处理函数：选自己墓地或自己场上表侧表示的1只怪兽除外，记录其种族/属性/同调种类后，按不死族、炎属性、同调的顺序各能选择适用对应效果。
function c52711246.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示信息：请选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让自己从自己怪兽区·墓地恰好选择1只满足过滤条件且不受王家长眠之谷影响的怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c52711246.filter),tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil)
	local tc=g:GetFirst()
	if not tc then return end
	local b1=tc:IsRace(RACE_ZOMBIE)
	local b2=tc:IsAttribute(ATTRIBUTE_FIRE)
	local b3=tc:IsType(TYPE_SYNCHRO)
	-- 若成功将该怪兽表侧表示除外，则进入后续分支适用判定。
	if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0 then
		-- 获取自己场上全部表侧表示怪兽的卡片组，供不死族分支使用。
		local g1=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
		-- 获取双方场上全部魔法·陷阱卡的卡片组，供炎属性分支使用。
		local g2=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil,TYPE_SPELL+TYPE_TRAP)
		-- 获取双方场上全部怪兽的卡片组，供同调分支使用。
		local g3=Duel.GetMatchingGroup(nil,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		-- 若除外的怪兽是不死族、自己场上有表侧表示怪兽，则询问是否适用攻击力上升300的效果。
		if b1 and #g1>0 and Duel.SelectYesNo(tp,aux.Stringid(52711246,1)) then  --"是否把全部怪兽的攻击力上升？"
			local t1=g1:GetFirst()
			while t1 do
				-- ●不死族：自己场上的全部怪兽的攻击力上升300。
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_UPDATE_ATTACK)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				e1:SetValue(300)
				t1:RegisterEffect(e1)
				t1=g1:GetNext()
			end
		end
		-- 若除外的怪兽是炎属性、场上有魔法·陷阱卡，则询问是否适用破坏1张魔法·陷阱卡的效果。
		if b2 and #g2>0 and Duel.SelectYesNo(tp,aux.Stringid(52711246,2)) then  --"是否把魔法·陷阱卡破坏？"
			-- 中断当前效果处理，使之后的破坏与之前的除外/加攻视为不同时处理（会影响错时点判定）。
			Duel.BreakEffect()
			-- 向自己发送选择提示信息：请选择要破坏的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			local t2=g2:Select(tp,1,1,nil)
			-- 显示选中的那张魔法·陷阱卡的提示动画（广义选对象提示，不入连锁）。
			Duel.HintSelection(t2)
			-- 以效果原因破坏选中的1张魔法·陷阱卡。（诊断辨析[YGO402]：e1的SetCategory未包含CATEGORY_DESTROY；因炎属性/同调分支在发动时不确定是否适用，SetOperationInfo不声明破坏是正确的，避免误触星尘龙等；但e1:SetCategory缺少CATEGORY_DESTROY会令仅依赖GetCategory的分类查询漏检此卡）。
			Duel.Destroy(t2,REASON_EFFECT)
		end
		-- 若除外的怪兽是同调怪兽、场上有怪兽，则询问是否适用破坏1只怪兽的效果。
		if b3 and #g3>0 and Duel.SelectYesNo(tp,aux.Stringid(52711246,3)) then  --"是否把怪兽破坏？"
			-- 中断当前效果处理，使之后的怪兽破坏视为不同时处理。
			Duel.BreakEffect()
			-- 向自己发送选择提示信息：请选择要破坏的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			local t3=g3:Select(tp,1,1,nil)
			-- 显示选中的那只怪兽的提示动画。
			Duel.HintSelection(t3)
			-- 以效果原因破坏选中的1只怪兽。（同第60行YGO402说明：e1的SetCategory未包含CATEGORY_DESTROY，发动时不保证适用故SetOperationInfo不声明破坏，但静态分类本身存在遗漏）。
			Duel.Destroy(t3,REASON_EFFECT)
		end
	end
end
