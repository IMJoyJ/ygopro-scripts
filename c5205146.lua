--無限起動ロードローラー
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡在手卡·墓地存在，机械族·地属性怪兽被解放的场合或者被表侧表示除外的场合才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
-- ②：持有这张卡作为素材中的原本种族是机械族的超量怪兽得到以下效果。
-- ●只要这张卡在怪兽区域存在，对方场上的表侧表示怪兽变成守备表示，守备力下降1000。
function c5205146.initial_effect(c)
	-- 注册“此卡已在墓地”状态记录辅助效果，防止在同一连锁中不合规地重复判定自身被解放/除外
	local e0=aux.AddThisCardInGraveAlreadyCheck(c)
	-- ①：这张卡在手卡·墓地存在，机械族·地属性怪兽被解放的场合或者被表侧表示除外的场合才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(5205146,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_RELEASE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,5205146)
	e1:SetLabelObject(e0)
	e1:SetCondition(c5205146.spcon)
	e1:SetTarget(c5205146.sptg)
	e1:SetOperation(c5205146.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_REMOVE)
	c:RegisterEffect(e2)
	-- ②：持有这张卡作为素材中的原本种族是机械族的超量怪兽得到以下效果。●只要这张卡在怪兽区域存在，对方场上的表侧表示怪兽变成守备表示，守备力下降1000。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_XMATERIAL+EFFECT_TYPE_FIELD)
	-- 【脚本旗标错配 YGO332】为 EFFECT_TYPE_XMATERIAL+EFFECT_TYPE_FIELD 效果 e3 错误设置了 EFFECT_FLAG_SINGLE_RANGE。经核查 ocgcore effect.cpp 的 effect::is_available：因同时含 EFFECT_TYPE_FIELD，引擎走 FIELD 分支直接校验 in_range(phandler)，不读取 EFFECT_FLAG_SINGLE_RANGE，故该错配不影响实际生效，但属冗余错误旗标，应删除该 SetProperty 调用
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_SET_POSITION)
	e3:SetTargetRange(0,LOCATION_MZONE)
	e3:SetCondition(c5205146.matcheck)
	e3:SetTarget(c5205146.postg)
	e3:SetValue(POS_FACEUP_DEFENSE)
	c:RegisterEffect(e3)
	-- 【脚本旗标错配 YGO332】克隆 e3 生成守备力下降1000的效果 e4，同时继承了错配的冗余旗标 EFFECT_FLAG_SINGLE_RANGE；同 e3，在 ocgcore 中不导致失效，但应从源效果 e3 处移除该旗标
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	e4:SetValue(-1000)
	c:RegisterEffect(e4)
end
-- 事件卡过滤函数：若处于除外区则必须因解放或呈表侧表示；并排查与墓地状态检查标记冲突的情况，随后分别按离场前/当前属性种族判定是否为机械族·地属性
function c5205146.cfilter(c,se)
	if c:IsLocation(LOCATION_REMOVED)
		and not (c:IsReason(REASON_RELEASE) or c:IsFaceup()) then return false end
	if not (se==nil or c:GetReasonEffect()~=se) then return false end
	if c:IsPreviousLocation(LOCATION_MZONE) then
		return c:GetPreviousAttributeOnField()&ATTRIBUTE_EARTH>0 and c:GetPreviousRaceOnField()&RACE_MACHINE>0
	else
		return c:IsAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_MACHINE)
	end
end
-- 效果①的发动条件函数：确认引发事件的卡中存在符合条件的机械族·地属性怪兽，且不包含这张卡自身
function c5205146.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local se=e:GetLabelObject():GetLabelObject()
	return eg:IsExists(c5205146.cfilter,1,nil,se) and not eg:IsContains(c)
end
-- 效果①的目标函数：检查自己怪兽区有空位且自身可被特殊召唤，并设置操作信息
function c5205146.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动条件检查：确认自己怪兽区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置连锁操作信息：预计特殊召唤自身1只
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 效果①的处理函数：若自身仍与效果有联系则特殊召唤到自己场上，并附加离场时除外的重定向效果
function c5205146.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若自身仍与效果有联系且以表侧表示特殊召唤成功，则进入附加离场除外效果的分支
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
end
-- 超量素材获得效果的条件函数：持有这张卡作为素材的超量怪兽其原本种族必须为机械族
function c5205146.matcheck(e)
	return e:GetHandler():GetOriginalRace()==RACE_MACHINE
end
-- 超量素材获得效果的目标筛选函数：限定影响对方场上表侧表示的怪兽
function c5205146.postg(e,c)
	return c:IsFaceup()
end
