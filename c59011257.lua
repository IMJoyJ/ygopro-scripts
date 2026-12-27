--フォーリンチーター
-- 效果：
-- ①：这张卡只要在怪兽区域存在，不能解放，也不能作为融合·同调·超量·连接召唤的素材。
-- ②：这张卡在怪兽区域存在的状态，对方场上有怪兽特殊召唤的场合，以那之内的1只为对象发动。这张卡的控制权移给作为对象的怪兽的控制者。这只怪兽表侧表示存在期间，作为对象的怪兽不能解放，也不能作为融合·同调·超量·连接召唤的素材。
local s,id,o=GetID()
-- 初始化卡片效果：注册①不能解放也不能作为融合·同调·超量·连接素材的永续效果e1~e6，并注册②的合并延迟事件及控制权转移诱发必发效果e7
function s.initial_effect(c)
	-- ①：这张卡只要在怪兽区域存在，不能解放，也不能作为融合·同调·超量·连接召唤的素材。（通过e1设置不能用于上级召唤解放，随后克隆出e2~e6分别限制其他解放与各召唤素材）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UNRELEASABLE_SUM)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UNRELEASABLE_NONSUM)
	c:RegisterEffect(e2)
	local e3=e1:Clone()
	e3:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
	e3:SetValue(s.fuslimit)
	c:RegisterEffect(e3)
	local e4=e1:Clone()
	e4:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
	c:RegisterEffect(e4)
	local e5=e1:Clone()
	e5:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
	c:RegisterEffect(e5)
	local e6=e1:Clone()
	e6:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	c:RegisterEffect(e6)
	-- 为自身注册合并的延迟事件监听，将同一连锁内的特殊召唤成功事件合并为custom_code，避免多次触发②效果
	local custom_code=aux.RegisterMergedDelayedEvent_ToSingleCard(c,id,EVENT_SPSUMMON_SUCCESS)
	-- ②：这张卡在怪兽区域存在的状态，对方场上有怪兽特殊召唤的场合，以那之内的1只为对象发动。这张卡的控制权移给作为对象的怪兽的控制者。
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(id,1))  --"转移控制权"
	e7:SetCategory(CATEGORY_CONTROL)
	e7:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e7:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e7:SetRange(LOCATION_MZONE)
	e7:SetCode(custom_code)
	e7:SetCondition(s.ctcon)
	e7:SetTarget(s.cttg)
	e7:SetOperation(s.ctop)
	c:RegisterEffect(e7)
end
-- 融合素材限制函数：仅在融合召唤时禁止作为素材
function s.fuslimit(e,c,sumtype)
	return sumtype==SUMMON_TYPE_FUSION
end
-- 过滤函数：判定事件卡组中的怪兽是否由对方控制
function s.filter(c,e,tp)
	return c:IsControler(1-tp)
end
-- ②效果的Condition函数：检查本次特殊召唤的怪兽中是否存在对方控制的怪兽
function s.ctcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.filter,1,nil,nil,tp)
end
-- ②效果的目标过滤函数：判定怪兽由对方控制、属于本次事件卡组且自身控制权可以转移
function s.indfilter(c,g,tp,ec)
	return c:IsControler(1-tp) and g:IsContains(c) and ec:IsControlerCanBeChanged()
end
-- ②效果的Target函数：校验已选对象合法性，必发效果直接返回true，选取1只满足条件的对方特召怪兽为对象并登记控制权变更操作信息
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsControler(1-tp) and eg:IsContains(chkc) and c:IsControlerCanBeChanged() end
	if chk==0 then return true end
	-- 让玩家选择对方场上1只满足indfilter条件的怪兽作为效果对象
	Duel.SelectTarget(tp,s.indfilter,tp,0,LOCATION_MZONE,1,1,nil,eg,tp,c)
	-- 设置连锁操作信息：预期改变这张卡自身的控制权（CATEGORY_CONTROL）
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,e:GetHandler(),1,0,0)
end
-- ②效果的Operation函数：确认自身和对象仍在场且关联后将自身控制权移给对方，建立永续对象关系并对对象施加不能解放和不能作为各类素材的限制（缺陷：e1~e6设置了SetRange(LOCATION_MZONE)却缺少EFFECT_FLAG_SINGLE_RANGE）
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取②效果所选取的对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToChain() and tc and tc:IsRelateToChain() and tc:IsType(TYPE_MONSTER) then
		if tc:IsControler(1-tp) then
			-- 将这张卡的控制权转移给对方
			Duel.GetControl(c,1-tp)
		end
		c:SetCardTarget(tc)
		-- 这只怪兽表侧表示存在期间，作为对象的怪兽不能解放，也不能作为融合·同调·超量·连接召唤的素材。（通过e1~e6对对象怪兽施加制限；缺陷：缺少EFFECT_FLAG_SINGLE_RANGE导致SetRange不生效）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
		e1:SetCode(EFFECT_UNRELEASABLE_SUM)
		-- 设置e1的生效范围为怪兽区域（缺陷[YGO302]：e1为EFFECT_TYPE_SINGLE但SetProperty仅设置了EFFECT_FLAG_SET_AVAILABLE，缺少EFFECT_FLAG_SINGLE_RANGE，导致ocgcore不会检查此SetRange限制；虽有nrcon永续对象检查与RESETS_STANDARD兜底，但规范写法应在SetProperty中合并EFFECT_FLAG_SINGLE_RANGE或删除多余的SetRange）
		e1:SetRange(LOCATION_MZONE)
		e1:SetCondition(s.nrcon)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 克隆e1创建不能做上级召唤以外解放的e2（缺陷[YGO332]：继承自e1的SetRange(LOCATION_MZONE)因缺少EFFECT_FLAG_SINGLE_RANGE而不会生效，应随e1一并合并EFFECT_FLAG_SINGLE_RANGE或移除SetRange）
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UNRELEASABLE_NONSUM)
		tc:RegisterEffect(e2)
		-- 克隆e1创建不能作为融合召唤素材的e3（缺陷[YGO332]：继承自e1的SetRange(LOCATION_MZONE)因缺少EFFECT_FLAG_SINGLE_RANGE而不会生效，应随e1一并合并EFFECT_FLAG_SINGLE_RANGE或移除SetRange）
		local e3=e1:Clone()
		e3:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
		e3:SetValue(s.fuslimit)
		tc:RegisterEffect(e3)
		-- 克隆e1创建不能作为同调召唤素材的e4（缺陷[YGO332]：继承自e1的SetRange(LOCATION_MZONE)因缺少EFFECT_FLAG_SINGLE_RANGE而不会生效，应随e1一并合并EFFECT_FLAG_SINGLE_RANGE或移除SetRange）
		local e4=e1:Clone()
		e4:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
		tc:RegisterEffect(e4)
		-- 克隆e1创建不能作为超量召唤素材的e5（缺陷[YGO332]：继承自e1的SetRange(LOCATION_MZONE)因缺少EFFECT_FLAG_SINGLE_RANGE而不会生效，应随e1一并合并EFFECT_FLAG_SINGLE_RANGE或移除SetRange）
		local e5=e1:Clone()
		e5:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
		tc:RegisterEffect(e5)
		-- 克隆e1创建不能作为连接召唤素材的e6（缺陷[YGO332]：继承自e1的SetRange(LOCATION_MZONE)因缺少EFFECT_FLAG_SINGLE_RANGE而不会生效，应随e1一并合并EFFECT_FLAG_SINGLE_RANGE或移除SetRange）
		local e6=e1:Clone()
		e6:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
		tc:RegisterEffect(e6)
	end
end
-- 对象怪兽限制效果的生效条件：仅当原持有者（猎豹）仍对该怪兽保持永续对象关系时生效
function s.nrcon(e)
	return e:GetOwner():IsHasCardTarget(e:GetHandler())
end
