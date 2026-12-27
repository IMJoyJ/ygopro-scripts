--リトマスの死の剣士
-- 效果：
-- 「石蕊的死仪式」降临。
-- ①：这张卡只要在怪兽区域存在，不受陷阱卡的效果影响，不会被战斗破坏。
-- ②：陷阱卡在场上表侧表示存在的场合，这张卡的攻击力·守备力上升3000。
-- ③：仪式召唤的这张卡被对方破坏的场合，以自己或者对方的墓地1张陷阱卡为对象才能发动。那张卡在自己的魔法与陷阱区域盖放。
function c72566043.initial_effect(c)
	-- 记录卡名记述关联：本卡文本中记述了仪式魔法「石蕊的死仪式」（8955148）
	aux.AddCodeList(c,8955148)
	c:EnableReviveLimit()
	-- ①：这张卡只要在怪兽区域存在，不受陷阱卡的效果影响，
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetValue(c72566043.efilter)
	c:RegisterEffect(e1)
	-- 不会被战斗破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ②：陷阱卡在场上表侧表示存在的场合，这张卡的攻击力·守备力上升3000。（注：L51 的 atkcon 误读取了永续效果不存在的形参 tp）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c72566043.atkcon)
	e3:SetValue(3000)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e4)
	-- ③：仪式召唤的这张卡被对方破坏的场合，以自己或者对方的墓地1张陷阱卡为对象才能发动。那张卡在自己的魔法与陷阱区域盖放。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(72566043,0))
	e5:SetCategory(CATEGORY_SSET)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_DESTROYED)
	e5:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e5:SetCondition(c72566043.setcon)
	e5:SetTarget(c72566043.settg)
	e5:SetOperation(c72566043.setop)
	c:RegisterEffect(e5)
end
-- ①效果免疫过滤函数：判定施加的效果是否属于陷阱卡效果（TYPE_TRAP）
function c72566043.efilter(e,te)
	return te:IsActiveType(TYPE_TRAP)
end
-- ②效果过滤函数：判断卡片是否为表侧表示的陷阱卡
function c72566043.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_TRAP)
end
-- ②效果适用条件：判断场上是否存在表侧表示陷阱卡（【脚本缺陷(YGO315)】永续效果 condition 仅传 1 个参数 e，形参 tp 恒为 nil）
function c72566043.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本真缺陷(YGO315)】ocgcore 的 effect::is_available 调用非发动型/永续效果 condition 时仅传入参数 (e)，此处的 tp 运行时恒为 nil（lua_tointeger 对 nil 隐式转为玩家0，恰因两侧均为 LOCATION_ONFIELD 对称查询而未暴露行为差异）；应改用 e:GetHandlerPlayer() 或明确传入 0
	return Duel.IsExistingMatchingCard(c72566043.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end
-- ③效果发动条件：被对方（rp==1-tp）破坏，且破坏前在己方怪兽区域控制、属于仪式召唤出场的自身
function c72566043.setcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
		and c:IsSummonType(SUMMON_TYPE_RITUAL)
end
-- ③效果取对象过滤函数：判断卡片是否为陷阱卡且可盖放至己方魔陷区（若为对方墓地的卡则无视对方场地限制但需己方魔陷区有空位）
function c72566043.setfilter(c,tp)
	local chk=not c:IsControler(tp)
	-- 检查是否为陷阱卡、可否盖放（对方卡传入 ignore_field=true），且若为对方卡则确认己方魔陷区至少有1个空位
	return c:IsType(TYPE_TRAP) and c:IsSSetable(chk) and (not chk or Duel.GetLocationCount(tp,LOCATION_SZONE)>0)
end
-- ③效果目标与发动前检查：验证并选择自己或对方墓地1张符合条件的陷阱卡为对象，设置涉及墓地操作信息
function c72566043.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c72566043.setfilter(chkc,tp) end
	-- 发动前检查自己或对方墓地是否存在至少1张满足 setfilter 的陷阱卡
	if chk==0 then return Duel.IsExistingTarget(c72566043.setfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,tp) end
	-- 发送提示消息：请选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让己方从自己或对方墓地选择1张满足 setfilter 的陷阱卡作为发动对象
	local g=Duel.SelectTarget(tp,c72566043.setfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,tp)
	-- 设置离开墓地操作信息（CATEGORY_LEAVE_GRAVE）：对象为选中的陷阱卡 g，数量为1
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- ③效果处理：若对象陷阱卡仍与本效果有联系，则将其盖放至己方魔法与陷阱区域
function c72566043.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁时选择的唯一对象陷阱卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将选中的陷阱卡盖放至己方魔法与陷阱区域
		Duel.SSet(tp,tc)
	end
end
