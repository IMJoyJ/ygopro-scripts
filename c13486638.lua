--RR－ファントム・クロー
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：怪兽的效果发动时，把自己场上的暗属性超量怪兽1个超量素材取除才能发动。那个发动无效并破坏。为这张卡发动而取除的超量素材是「幻影骑士团」、「急袭猛禽」、「超量龙」卡的场合，再选自己场上1只「急袭猛禽」超量怪兽，那个攻击力上升这个效果破坏的怪兽的原本攻击力数值。
function c13486638.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：怪兽的效果发动时，把自己场上的暗属性超量怪兽1个超量素材取除才能发动。那个发动无效并破坏。为这张卡发动而取除的超量素材是「幻影骑士团」、「急袭猛禽」、「超量龙」卡的场合，再选自己场上1只「急袭猛禽」超量怪兽，那个攻击力上升这个效果破坏的怪兽的原本攻击力数值。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	-- 设置此卡的发动次数限制为每回合1次（绑定卡号13486638）。【真实脚本缺陷 YGO263】卡文明文为「这个卡名的卡在1回合只能发动1张」（誓约次数限制），但此处缺少+EFFECT_COUNT_CODE_OATH；导致此卡的发动被无效时仍会错误计入回合次数，使玩家无法在同一回合发动第2张同名卡。正确写法应为 e1:SetCountLimit(1,13486638+EFFECT_COUNT_CODE_OATH)
	e1:SetCountLimit(1,13486638)
	e1:SetCondition(c13486638.condition)
	e1:SetCost(c13486638.cost)
	e1:SetTarget(c13486638.target)
	e1:SetOperation(c13486638.operation)
	c:RegisterEffect(e1)
end
-- 发动条件函数：触发连锁的效果为怪兽效果，且该连锁的发动可以被无效
function c13486638.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查触发效果re是否为怪兽效果(TYPE_MONSTER)且连锁ev能否被无效
	return re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
end
-- 代价过滤函数：筛选自己场上表侧表示、暗属性、超量怪兽且至少能取除1个超量素材的怪兽
function c13486638.cfilter(c,tp)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_XYZ)
		and c:CheckRemoveOverlayCard(tp,1,REASON_COST)
end
-- 发动代价函数：选择自己场上1只符合条件的暗属性超量怪兽取除1个超量素材，并记录所取除素材是否属于「急袭猛禽」「幻影骑士团」「超量龙」字段
function c13486638.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己怪兽区是否存在可取除超量素材的暗属性超量怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c13486638.cfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向玩家发送选择提示信息：请选择要取除超量素材的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DEATTACHFROM)  --"请选择要取除超量素材的怪兽"
	-- 让玩家选择1只符合cfilter条件的暗属性超量怪兽并取其对象
	local c=Duel.SelectMatchingCard(tp,c13486638.cfilter,tp,LOCATION_MZONE,0,1,1,nil,tp):GetFirst()
	c:RemoveOverlayCard(tp,1,1,REASON_COST)
	-- 获取刚刚通过RemoveOverlayCard实际取除的那张超量素材卡，用于后续字段判定
	local tc=Duel.GetOperatedGroup():GetFirst()
	if tc:IsSetCard(0xba,0x10db,0x2073) then
		e:SetLabel(1)
	else
		e:SetLabel(0)
	end
end
-- 发动目标与操作信息函数：登记无效发动与破坏（若原卡可破坏且仍有关联）的操作信息
function c13486638.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：无效连锁发动(eg中1张卡)
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若发动效果的怪兽可被破坏且仍与该效果有关联，登记破坏操作信息(eg中1张卡)
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 强化效果对象过滤函数：筛选自己场上表侧表示的「急袭猛禽」(0xba)超量怪兽
function c13486638.tgfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xba) and c:IsType(TYPE_XYZ)
end
-- 效果处理函数：无效并破坏怪兽效果后，若发动时取除的素材标签e:GetLabel()==1（属于指定三字段之一），可选自己场上1只「急袭猛禽」超量怪兽，使其攻击力上升被破坏怪兽的原本攻击力
function c13486638.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 先无效发动并在仍有关联时破坏该怪兽，确认破坏成功且取除的素材满足三字段条件(Label==1)才执行后续加攻
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) and Duel.Destroy(eg,REASON_EFFECT)>0 and e:GetLabel()==1 then
		-- 向玩家发送选择提示信息：请选择自己的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELF)  --"请选择自己的卡"
		-- 从自己主要怪兽区选择1只表侧表示的「急袭猛禽」超量怪兽
		local g=Duel.SelectMatchingCard(tp,c13486638.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
		local tc=g:GetFirst()
		if tc then
			-- 显示所选「急袭猛禽」超量怪兽被选中的提示动画（非取对象选择）
			Duel.HintSelection(g)
			-- 那个攻击力上升这个效果破坏的怪兽的原本攻击力数值。（赋予永久攻击力上升效果，直至离场或标准重置）
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(eg:GetFirst():GetBaseAttack())
			tc:RegisterEffect(e1)
		end
	end
end
