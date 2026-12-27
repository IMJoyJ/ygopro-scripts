--魔鍵闘争
-- 效果：
-- ①：以自己墓地的通常怪兽、「魔键」怪兽、「魔键-马夫提亚」之内1张为对象才能发动。那张卡回到卡组。连锁对方的魔法·陷阱·怪兽的效果的发动把这张卡发动的场合，再让衍生物以外的自己场上的通常怪兽以及「魔键」怪兽不受那个对方的效果影响。
function c54408264.initial_effect(c)
	-- ①：以自己墓地的通常怪兽、「魔键」怪兽、「魔键-马夫提亚」之内1张为对象才能发动。那张卡回到卡组。连锁对方的魔法·陷阱·怪兽的效果的发动把这张卡发动的场合，再让衍生物以外的自己场上的通常怪兽以及「魔键」怪兽不受那个对方的效果影响。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c54408264.target)
	e1:SetOperation(c54408264.activate)
	c:RegisterEffect(e1)
end
-- 定义对象筛选条件：通常怪兽、「魔键」怪兽或「魔键-马夫提亚」（99426088），且能返回卡组
function c54408264.filter(c)
	return (c:IsType(TYPE_NORMAL) or c:IsType(TYPE_MONSTER) and c:IsSetCard(0x165) or c:IsCode(99426088)) and c:IsAbleToDeck()
end
-- 效果target函数：检查并选择自己墓地1张符合条件的卡作为对象，设置回卡组操作信息
function c54408264.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c54408264.filter(chkc) end
	-- 发动条件检查：确认自己墓地存在至少1张符合filter的对象卡
	if chk==0 then return Duel.IsExistingTarget(c54408264.filter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家提示选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 选择自己墓地1张符合filter的卡作为对象
	local g=Duel.SelectTarget(tp,c54408264.filter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置当前连锁的CATEGORY_TODECK操作信息，对象为g、数量为1
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
-- 效果operation函数：将对象卡返回卡组并洗牌；若为连锁对方卡片效果的发动而发动此卡，则再使自己场上衍生物以外的通常怪兽及「魔键」怪兽不受该对方效果影响
function c54408264.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本效果所选取的唯一对象卡tc
	local tc=Duel.GetFirstTarget()
	-- 若对象仍与效果关联，则将其返回卡组并洗牌，且确认实际操作成功
	if tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
		-- 获取当前正在处理的连锁序号
		local ct=Duel.GetCurrentChain()
		if ct<2 then return end
		-- 获取上一个连锁(ct-1)所发动的效果te与发动玩家tep
		local te,tep=Duel.GetChainInfo(ct-1,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER)
		if tep==1-tp and e:IsHasType(EFFECT_TYPE_ACTIVATE) then
			-- 中断当前效果处理，使后续施加抗性视为与回卡组不同时处理
			Duel.BreakEffect()
			-- 连锁对方的魔法·陷阱·怪兽的效果的发动把这张卡发动的场合，再让衍生物以外的自己场上的通常怪兽以及「魔键」怪兽不受那个对方的效果影响。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetCode(EFFECT_IMMUNE_EFFECT)
			e1:SetTargetRange(LOCATION_MZONE,0)
			e1:SetTarget(c54408264.etarget)
			e1:SetValue(c54408264.efilter)
			e1:SetLabelObject(te)
			-- 【真实写法瑕疵/YGO334】全局效果e1(经Duel.RegisterEffect注册)的SetReset包含了无效标志RESET_EVENT。据ocgcore源码(effect.cpp:630-640)，RESET_EVENT仅在带高位事件位(0xffff0000)且作用于卡片事件重置时有效，对全局效果无意义；此处仅RESET_CHAIN实际生效（连锁结束时重置），功能不受影响，但应精简为e1:SetReset(RESET_CHAIN)。
			e1:SetReset(RESET_EVENT+RESET_CHAIN)
			-- 将全局抗性效果e1注册给玩家tp（至连锁结束重置）
			Duel.RegisterEffect(e1,tp)
		end
	end
end
-- 免疫判定函数：仅对LabelObject保存的那个对方发动效果te免疫
function c54408264.efilter(e,re)
	return re==e:GetLabelObject()
end
-- 抗性对象过滤函数：衍生物以外的通常怪兽或「魔键」怪兽
function c54408264.etarget(e,c)
	return not c:IsType(TYPE_TOKEN) and (c:IsType(TYPE_NORMAL) or c:IsSetCard(0x165))
end
