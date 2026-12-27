--装甲魔導士パズー
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡在手卡·墓地存在的场合，以自己场上1只表侧表示怪兽为对象才能发动。这张卡当作持有以下效果的装备魔法卡使用给那只怪兽装备。
-- ●只要自己基本分是4000以下，装备怪兽的攻击力·守备力上升2100。
-- ●对方发动的卡的效果的处理时，持有掷骰子效果的卡在自己场上存在的场合，可以把那个发动的效果无效。那之后，这张卡除外。
local s,id,o=GetID()
-- 初始化卡片效果：注册①从手卡·墓地将自身当作装备魔法卡装备给己方表侧表示怪兽的起动效果 e1，以及装备后用于无效对方发动效果并除外的永续效果 e2
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡在手卡·墓地存在的场合，以自己场上1只表侧表示怪兽为对象才能发动。这张卡当作持有以下效果的装备魔法卡使用给那只怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"装备"
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
	-- ●对方发动的卡的效果的处理时，持有掷骰子效果的卡在自己场上存在的场合，可以把那个发动的效果无效。那之后，这张卡除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	-- 设置效果分类为 CATEGORY_DISABLE。（诊断确认/YGO402：e2 为不入连锁的 EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS 效果，SetCategory 仅用于入连锁效果，此处属冗余写法；不影响 Duel.NegateEffect 的实际运行，但规范上可删除）
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.discon)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选处于表侧表示的怪兽
function s.eqfilter(c)
	return c:IsFaceup()
end
-- ①效果的 target 函数：检查自己魔陷区有空位且存在表侧表示怪兽可供选择为装备对象
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.eqfilter(chkc) end
	-- 发动可行性检测：检查自己魔法与陷阱区域是否还有至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 继续检测自己怪兽区是否存在至少1只表侧表示怪兽作为装备对象
		and Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向己方玩家发送选择提示信息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	local c=e:GetHandler()
	-- 让己方玩家选择自己场上1只表侧表示怪兽作为装备对象
	Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记将自身装备(CATEGORY_EQUIP)的操作信息
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,c,1,0,0)
	if c:IsLocation(LOCATION_GRAVE) then
		-- 若发动时这张卡位于墓地，追加登记离开墓地(CATEGORY_LEAVE_GRAVE)的操作信息
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
	end
end
-- ①效果的 operation 处理函数：确认自身与对象仍有效后执行装备，并给自身赋予装备对象限制、LP4000以下攻守上升2100及用于启用②无效效果的标记
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的自己场上表侧表示怪兽对象 tc
	local tc=Duel.GetFirstTarget()
	-- 检查自身仍与当前连锁保持联系，且（若在墓地）不受「王家长眠之谷」等墓地效果无效化影响
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 检查是否无法完成装备（魔陷区无空位、对象变为里侧、对象与连锁失去联系或已不在怪兽区）
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsFacedown() or not tc:IsRelateToChain() or not tc:IsLocation(LOCATION_MZONE) then
			-- 若无法完成装备，则以规则原因(REASON_RULE)将这张卡送去墓地
			Duel.SendtoGrave(c,REASON_RULE)
			return
		end
		-- 尝试将这张卡 c 作为装备卡装备给对象怪兽 tc；若装备失败则直接返回
		if not Duel.Equip(tp,c,tc) then return end
		-- 这张卡当作持有以下效果的装备魔法卡使用给那只怪兽装备。（注册不可被无效的 EFFECT_EQUIP_LIMIT 限制效果，将装备对象绑定为 tc）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetLabelObject(tc)
		e1:SetValue(s.eqlimit)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		-- ●只要自己基本分是4000以下，装备怪兽的攻击力·守备力上升2100。（注册受 atkcon 控制的装备怪兽攻击力上升2100效果，后续 clone 为守备力）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_EQUIP)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetValue(2100)
		e2:SetCondition(s.atkcon)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e2)
		local e3=e2:Clone()
		e3:SetCode(EFFECT_UPDATE_DEFENSE)
		c:RegisterEffect(e3)
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
	end
end
-- 装备对象限制的 value 函数：仅允许装备给 LabelObject 记录的目标怪兽 tc
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 攻守上升效果的 condition 条件函数：判断当前控制者基本分是否小于等于 4000
function s.atkcon(e)
	-- 返回当前控制者(e:GetHandlerPlayer())的基本分是否 <= 4000
	return Duel.GetLP(e:GetHandlerPlayer())<=4000
end
-- 过滤函数：筛选己方场上表侧表示且带有掷骰子效果标记(EFFECT_FLAG_DICE)的卡片
function s.disfilter(c)
	-- 判断卡片 c 是否为表侧表示且含有具有 EFFECT_FLAG_DICE 属性的效果
	return c:IsFaceup() and c:IsEffectProperty(aux.EffectPropertyFilter(EFFECT_FLAG_DICE))
end
-- 无效效果 e2 的 condition 条件函数：判断是否为对方发动且可被无效的连锁效果、己方场上有带掷骰子效果的卡、自身可除外且带有由①装备后赋予的标记
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前处理的连锁是否由对方发动(rp==1-tp)且该连锁效果可以被无效
	return rp==1-tp and Duel.IsChainDisablable(ev)
		-- 检查自己场上是否存在至少1张满足 disfilter 条件的表侧表示掷骰子效果卡片
		and Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_ONFIELD,0,1,nil)
		and e:GetHandler():IsAbleToRemove()
		and e:GetHandler():GetFlagEffect(id)>0
end
-- 无效效果 e2 的 operation 处理函数：询问己方是否适用效果；选择是且成功无效对方效果后，插入 BreakEffect 并将这张卡除外
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方玩家询问是否适用「装甲魔导士 帕智」将对方发动的效果无效
	if Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(id,2))  --"是否把效果无效？（装甲魔导士 帕智）"
		-- 若玩家选择适用，则使连锁 ev 的效果无效(Duel.NegateEffect)
		and Duel.NegateEffect(ev) then
		-- 中断效果处理(Duel.BreakEffect)，使该除外处理视为与无效不同时进行
		Duel.BreakEffect()
		-- 将这张卡自身以表侧表示按效果原因(REASON_EFFECT)除外
		Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
	end
end
