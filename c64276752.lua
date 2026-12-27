--アーク・リベリオン・エクシーズ・ドラゴン
-- 效果：
-- 5星怪兽×3
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：超量召唤的这张卡不会被效果破坏。
-- ②：把这张卡1个超量素材取除才能发动。这张卡的攻击力上升这张卡以外的场上的怪兽的原本攻击力的合计数值。这张卡有暗属性超量怪兽在作为超量素材的场合，再让这张卡以外的场上的全部表侧表示怪兽的效果无效化。这个效果的发动后，直到回合结束时自己不用这张卡不能攻击宣言。
function c64276752.initial_effect(c)
	-- 添加超量召唤手续：5星怪兽×3
	aux.AddXyzProcedure(c,nil,5,3)
	c:EnableReviveLimit()
	-- ①：超量召唤的这张卡不会被效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e1:SetCondition(c64276752.indcon)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：把这张卡1个超量素材取除才能发动。这张卡的攻击力上升这张卡以外的场上的怪兽的原本攻击力的合计数值。这张卡有暗属性超量怪兽在作为超量素材的场合，再让这张卡以外的场上的全部表侧表示怪兽的效果无效化。这个效果的发动后，直到回合结束时自己不用这张卡不能攻击宣言。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(64276752,0))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,64276752)
	e2:SetCost(c64276752.cost)
	e2:SetTarget(c64276752.target)
	e2:SetOperation(c64276752.operation)
	c:RegisterEffect(e2)
end
-- ①效果的适用条件：确认这张卡是否为超量召唤出场
function c64276752.indcon(e)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- ②效果的发动代价：检查并取除这张卡1个超量素材
function c64276752.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②效果的发动检查：确认场上除这张卡外的表侧表示怪兽原本攻击力合计大于0
function c64276752.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：计算双方怪兽区除自身外表侧表示怪兽的原本攻击力总和是否大于0
	if chk==0 then return Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,e:GetHandler()):GetSum(Card.GetBaseAttack)>0 end
end
-- 超量素材过滤函数：判断卡片是否为暗属性超量怪兽
function c64276752.mgfilter(c)
	return c:IsType(TYPE_XYZ) and c:IsAttribute(ATTRIBUTE_DARK)
end
-- ②效果的处理：自身攻击力上升场上其他表侧表示怪兽原本攻击力之和，若持有暗属性超量怪兽素材则无效其他表侧表示怪兽效果，最后附加本回合自己只有此卡能攻击宣言的限制
function c64276752.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 计算双方怪兽区除这张卡以外的全部表侧表示怪兽的原本攻击力总和
		local atk=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,c):GetSum(Card.GetBaseAttack)
		if atk>0 then
			-- 这张卡的攻击力上升这张卡以外的场上的怪兽的原本攻击力的合计数值。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			e1:SetValue(atk)
			c:RegisterEffect(e1)
			local mg=c:GetOverlayGroup()
			if mg:IsExists(c64276752.mgfilter,1,nil) then
				-- 获取双方怪兽区除这张卡外全部符合aux.NegateMonsterFilter的表侧表示怪兽
				local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,c)
				-- 遍历场上其他待无效化的表侧表示怪兽，逐只施加无效效果
				for tc in aux.Next(g) do
					-- 再让这张卡以外的场上的全部表侧表示怪兽的效果无效化（赋予EFFECT_DISABLE）。
					local e2=Effect.CreateEffect(c)
					e2:SetType(EFFECT_TYPE_SINGLE)
					e2:SetCode(EFFECT_DISABLE)
					e2:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e2)
					-- 再让这张卡以外的场上的全部表侧表示怪兽的效果无效化（赋予EFFECT_DISABLE_EFFECT，缺少SetValue(RESET_TURN_SET)缺陷）。
					local e3=Effect.CreateEffect(c)
					e3:SetType(EFFECT_TYPE_SINGLE)
					-- 脚本缺陷(YGO307)：e3(EFFECT_DISABLE_EFFECT)缺少e3:SetValue(RESET_TURN_SET)。经ocgcore源码processor.cpp(第2067/4115行)确认，引擎创建EFFECT_DISABLE_CHAIN时使用RESET_EVENT|deffect->get_value()而不继承e3自身的RESETS_STANDARD，缺省时deffect->get_value()为0，导致目标怪兽发动效果后若变为里侧表示，其无效状态不会重置仍会被错误无效；应补充e3:SetValue(RESET_TURN_SET)
					e3:SetCode(EFFECT_DISABLE_EFFECT)
					e3:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e3)
				end
			end
		end
	end
	-- 这个效果的发动后，直到回合结束时自己不用这张卡不能攻击宣言。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e0:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e0:SetTargetRange(LOCATION_MZONE,0)
	e0:SetTarget(c64276752.ftarget)
	e0:SetLabel(c:GetFieldID())
	e0:SetReset(RESET_PHASE+PHASE_END)
	-- 将禁止除这张卡以外的怪兽攻击宣言的场地效果注册给操作玩家
	Duel.RegisterEffect(e0,tp)
end
-- 攻击限制过滤函数：限制FieldID与发动时记录的此卡不同的怪兽不能攻击宣言
function c64276752.ftarget(e,c)
	return e:GetLabel()~=c:GetFieldID()
end
