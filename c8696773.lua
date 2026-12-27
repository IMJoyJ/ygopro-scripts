--陽炎獣 ヒュドラー
-- 效果：
-- 只要这张卡在场上表侧表示存在，对方不能把这张卡作为卡的效果的对象，自己不能把炎属性以外的怪兽特殊召唤。此外，这张卡为素材的超量怪兽得到以下效果。
-- ●这次超量召唤成功时，可以从自己墓地选择1只名字带有「阳炎兽」的怪兽在这张卡下面重叠作为超量素材。
function c8696773.initial_effect(c)
	-- 只要这张卡在场上表侧表示存在，对方不能把这张卡作为卡的效果的对象
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	-- 设置不能成为效果对象的判定函数为 aux.tgoval，即仅当发动玩家 rp 与控制者相同时允许取对象（免疫对方效果取对象）
	e1:SetValue(aux.tgoval)
	c:RegisterEffect(e1)
	-- 自己不能把炎属性以外的怪兽特殊召唤
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetTarget(c8696773.splimit)
	c:RegisterEffect(e2)
	-- 此外，这张卡为素材的超量怪兽得到以下效果。●这次超量召唤成功时，可以从自己墓地选择1只名字带有「阳炎兽」的怪兽在这张卡下面重叠作为超量素材。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_BE_MATERIAL)
	e3:SetProperty(EFFECT_FLAG_EVENT_PLAYER)
	e3:SetCondition(c8696773.effcon)
	e3:SetOperation(c8696773.effop)
	c:RegisterEffect(e3)
end
-- 定义特殊召唤限制函数 splimit，限制玩家特殊召唤炎属性以外的怪兽
function c8696773.splimit(e,c,tp,sumtp,sumpos)
	-- [静态诊断核实/误报说明] 诊断 YGO392 称 `c:GetAttribute()~=ATTRIBUTE_FIRE` 面对多属性怪兽会错判，但核实官方 FAQ fid=23509 与 ocgcore libcard.cpp 后可知：同时含炎属性与其他属性的怪兽既视为炎属性也视为炎属性以外的怪兽，而 `~=ATTRIBUTE_FIRE` 对炎+其他属性怪兽同样返回 true（禁止特招），与 `c:IsNonAttribute(ATTRIBUTE_FIRE)`（检查 `get_attribute() & (ATTRIBUTE_ALL & ~ATTRIBUTE_FIRE)`）在单/多属性怪兽上判定完全一致，真正会错判的是 `not c:IsAttribute(ATTRIBUTE_FIRE)`；仅对属性值为 0 等异常值有差异，推荐改用 `c:IsNonAttribute(ATTRIBUTE_FIRE)` 以符合规范写法。
	return c:GetAttribute()~=ATTRIBUTE_FIRE
end
-- 定义赋予效果的触发条件 effcon：当这张卡作为超量召唤的素材（r==REASON_XYZ）时返回 true
function c8696773.effcon(e,tp,eg,ep,ev,re,r,rp)
	return r==REASON_XYZ
end
-- 定义赋予效果的操作函数 effop：在被超量召唤的怪兽 rc 上注册“超量召唤成功时补充超量素材”的诱发选发效果，若 rc 原非效果怪兽则同时赋予效果怪兽属性
function c8696773.effop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=c:GetReasonCard()
	-- ●这次超量召唤成功时，可以从自己墓地选择1只名字带有「阳炎兽」的怪兽在这张卡下面重叠作为超量素材。
	local e1=Effect.CreateEffect(rc)
	e1:SetDescription(aux.Stringid(8696773,0))  --"补充素材"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c8696773.matcon)
	e1:SetTarget(c8696773.mattg)
	e1:SetOperation(c8696773.matop)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	rc:RegisterEffect(e1,true)
	if not rc:IsType(TYPE_EFFECT) then
		-- 若作为超量素材召唤出来的怪兽不是效果怪兽，则追加赋予其效果怪兽（TYPE_EFFECT）类别，使其能够正常拥有并发动上述获得的效果
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_ADD_TYPE)
		e2:SetValue(TYPE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		rc:RegisterEffect(e2,true)
	end
end
-- 定义赋予效果的发动条件 matcon：检查自身是否是以超量召唤（SUMMON_TYPE_XYZ）的方式特殊召唤
function c8696773.matcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- 定义素材筛选函数 matfilter：检查卡片是否为卡名带有「阳炎兽」（0x107d）的怪兽且能够作为超量素材重叠
function c8696773.matfilter(c)
	return c:IsSetCard(0x107d) and c:IsType(TYPE_MONSTER) and c:IsCanOverlay()
end
-- 定义赋予效果的发动检测与取对象函数 mattg：确认自己墓地存在符合条件的「阳炎兽」怪兽并选择1只作为对象，同时声明离墓操作信息
function c8696773.mattg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c8696773.matfilter(chkc) end
	-- 发动可行性检查：确认自己墓地至少存在1只满足 matfilter 且可作为效果对象的「阳炎兽」怪兽
	if chk==0 then return Duel.IsExistingTarget(c8696773.matfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向操作玩家提示“请选择要作为超量素材的卡”的选择消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	-- 让操作玩家从自己墓地选择1只满足条件的「阳炎兽」怪兽并设为当前连锁的对象
	local g=Duel.SelectTarget(tp,c8696773.matfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 声明本次连锁的操作信息为涉及墓地移动的 CATEGORY_LEAVE_GRAVE，对象为所选的1张卡
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- 定义赋予效果的处理函数 matop：确认自身与对象卡仍与当前效果保持联系且对象仍可重叠后，将其作为自身的超量素材
function c8696773.matop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的第1个对象卡
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsCanOverlay() then
		-- 将对象卡 tc 作为这张卡的超量素材重叠到其下方
		Duel.Overlay(c,Group.FromCards(tc))
	end
end
