--ムーンダンスの儀式
-- 效果：
-- ①：以自己场上1只没有超量素材的风属性超量怪兽为对象才能把这张卡发动。只要那只怪兽在场上存在，场上的表侧表示怪兽的效果无效化。作为对象的怪兽从场上离开时这张卡破坏。
-- ②：这张卡发动的回合的结束阶段发动。把场上的这张卡在这张卡的发动时作为对象的怪兽下面重叠作为超量素材。
function c14005031.initial_effect(c)
	-- ①：以自己场上1只没有超量素材的风属性超量怪兽为对象才能把这张卡发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(c14005031.target)
	e1:SetOperation(c14005031.activate)
	c:RegisterEffect(e1)
	-- 只要那只怪兽在场上存在，场上的表侧表示怪兽的效果无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(c14005031.disable)
	e2:SetCondition(c14005031.discon)
	e2:SetCode(EFFECT_DISABLE)
	c:RegisterEffect(e2)
	-- 作为对象的怪兽从场上离开时这张卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCondition(c14005031.descon)
	e3:SetOperation(c14005031.desop)
	c:RegisterEffect(e3)
end
-- 发动对象过滤函数：检查怪兽是否表侧表示、属于超量怪兽、当前没有超量素材且为风属性
function c14005031.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:GetOverlayCount()==0 and c:IsAttribute(ATTRIBUTE_WIND)
end
-- 卡的发动对象校验与选择：校验并选择自己场上1只符合c14005031.filter条件的风属性超量怪兽作为持续对象
function c14005031.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c14005031.filter(chkc) end
	-- 发动条件检查：确认自己场上存在至少1只没有超量素材的表侧表示风属性超量怪兽
	if chk==0 then return Duel.IsExistingTarget(c14005031.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家发送选择提示信息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让发动玩家从自己怪兽区域选择1只符合条件的超量怪兽作为对象
	Duel.SelectTarget(tp,c14005031.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 卡的发动处理函数：建立本卡与对象怪兽的持续对象关系，并在本卡上注册本回合结束阶段必发的叠放超量素材效果
function c14005031.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本卡发动时选取的对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) then
		c:SetCardTarget(tc)
		-- ②：这张卡发动的回合的结束阶段发动。把场上的这张卡在这张卡的发动时作为对象的怪兽下面重叠作为超量素材。
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(14005031,0))
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetRange(LOCATION_SZONE)
		e1:SetCountLimit(1)
		e1:SetOperation(c14005031.matop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- 效果无效化范围判定：检查怪兽当前类型或原本类型是否为效果怪兽
function c14005031.disable(e,c)
	return c:IsType(TYPE_EFFECT) or bit.band(c:GetOriginalType(),TYPE_EFFECT)==TYPE_EFFECT
end
-- 效果无效化的生效条件：只要本卡仍绑定着有效的持续对象怪兽即持续生效
function c14005031.discon(e)
	return e:GetHandler():GetFirstCardTarget()~=nil
end
-- 自毁条件判定：当持续对象怪兽存在于离场事件卡片组eg中时返回true
function c14005031.descon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	return tc and eg:IsContains(tc)
end
-- 自毁处理函数：作为对象的怪兽离开场上时破坏本卡自身
function c14005031.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因破坏本卡自身
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
-- ②效果的处理函数：取得本卡持续对象的怪兽，若仍存在则将本卡自身重叠到其下面作为超量素材
function c14005031.matop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetFirstCardTarget()
	if tc then
		-- 将本卡自身作为超量素材叠放到对象怪兽tc下面。（关于YGO322静态警告：核查ocgcore源码card::is_capable_overlay仅拦截衍生物、不在场上且禁止状态、或无法变更控制权的对方卡；此处被叠放的c为本卡自身且为自己控制的非衍生物卡，该警告属误报）
		Duel.Overlay(tc,Group.FromCards(c))
	end
end
