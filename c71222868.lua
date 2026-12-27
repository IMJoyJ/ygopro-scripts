--RR－ライジング・リベリオン・ファルコン
-- 效果：
-- 鸟兽族13星怪兽×5
-- ①：这张卡超量召唤的场合才能发动。对方场上的卡全部破坏。那之后，这张卡有「急袭猛禽」超量怪兽3种类以上在作为素材的场合，给与对方这个效果破坏的怪兽的原本攻击力合计数值的伤害。
-- ②：场上的这张卡不受其他卡的效果影响。
-- ③：1回合1次，把这张卡3个超量素材取除，以自己墓地1只「急袭猛禽」超量怪兽为对象才能发动。直到结束阶段，这张卡得到和那只怪兽相同的效果。
local s,id,o=GetID()
-- 初始化卡片「急袭猛禽-起翼叛逆猎鹰」，注册超量召唤手续与苏生限制，以及②不受其他卡效果影响、①超量召唤清场及条件烧血、③取除3素材复制墓地「急袭猛禽」超量怪兽效果的三个效果
function s.initial_effect(c)
	-- 为这张卡添加超量召唤手续：使用5只鸟兽族13星怪兽叠放
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_WINDBEAST),13,5)
	c:EnableReviveLimit()
	-- ②：场上的这张卡不受其他卡的效果影响。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.efilter)
	c:RegisterEffect(e1)
	-- ①：这张卡超量召唤的场合才能发动。对方场上的卡全部破坏。那之后，这张卡有「急袭猛禽」超量怪兽3种类以上在作为素材的场合，给与对方这个效果破坏的怪兽的原本攻击力合计数值的伤害。（注：YGO402真实缺陷——e2:SetCategory仅设置了CATEGORY_DESTROY而漏写了CATEGORY_DAMAGE，但destg已设置CATEGORY_DAMAGE且desop调用了Duel.Damage）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(s.descon)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	-- ③：1回合1次，把这张卡3个超量素材取除，以自己墓地1只「急袭猛禽」超量怪兽为对象才能发动。直到结束阶段，这张卡得到和那只怪兽相同的效果。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"得到效果"
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCost(s.copycost)
	e3:SetTarget(s.copytg)
	e3:SetOperation(s.copyop)
	c:RegisterEffect(e3)
end
-- 定义免疫过滤函数efilter：凡是效果拥有者不是这张卡自身的其他卡效果均不受影响
function s.efilter(e,te)
	return te:GetOwner()~=e:GetOwner()
end
-- 定义①效果发动条件函数descon：检查这张卡是否以超量召唤方式特殊召唤
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- 定义damval1函数：在发动时计算当前位于怪兽区的对方卡片的原本攻击力（不小于0），用于判断是否登记伤害OperationInfo
function s.damval1(c)
	if c:GetLocation()~=LOCATION_MZONE then return end
	return math.max(0,c:GetTextAttack())
end
-- 定义damval2函数：在破坏处理后计算原本位于怪兽区的被破坏卡片的原本攻击力（不小于0），用于计算实际伤害数值
function s.damval2(c)
	if c:GetPreviousLocation()~=LOCATION_MZONE then return end
	return math.max(0,c:GetTextAttack())
end
-- 定义①效果target函数：检查对方场上是否存在卡片，登记破坏操作信息，并在预计可造成伤害时登记伤害操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方场上的全部卡片组g
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	if chk==0 then return #g>0 end
	-- 登记连锁操作信息：预计破坏对方场上的全部卡片g
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	local atk=g:GetSum(s.damval1)
	-- 若对方场上怪兽的原本攻击力合计大于0，则登记伤害操作信息（进一步印证e2:SetCategory漏写CATEGORY_DAMAGE属于前后不一致的真实缺陷）
	if atk>0 then Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0) end
end
-- 定义xfilter函数：筛选超量怪兽且属于「急袭猛禽」（0xba）字段的卡，用于统计素材种类
function s.xfilter(c)
	return c:IsType(TYPE_XYZ) and c:IsSetCard(0xba)
end
-- 定义①效果operation函数：破坏对方场上全部卡片，若自身仍与效果有联系且有3种类以上「急袭猛禽」超量怪兽作为素材，则给与对方所破坏怪兽原本攻击力合计数值的伤害
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 重新获取处理时对方场上的全部卡片组g
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	-- 以效果原因破坏对方场上全部卡片，并确认实际破坏数量大于0且这张卡仍与当前效果有联系
	if Duel.Destroy(g,REASON_EFFECT)>0 and c:IsRelateToEffect(e)
		and c:GetOverlayGroup():Filter(s.xfilter,nil):GetClassCount(Card.GetCode)>=3 then
		-- 获取刚刚被Duel.Destroy实际破坏的卡片组dg
		local dg=Duel.GetOperatedGroup()
		local atk=dg:GetSum(s.damval2)
		if atk>0 then
			-- 中断当前效果处理，使破坏与随后的伤害处理视为不同时处理
			Duel.BreakEffect()
			-- 以效果原因给与对方数值为atk的伤害（缺陷/YGO402：e2:SetCategory仅设了CATEGORY_DESTROY而漏写了CATEGORY_DAMAGE，尽管destg已调用SetOperationInfo登记CATEGORY_DAMAGE，正确做法是在e2初始化时改为CATEGORY_DESTROY+CATEGORY_DAMAGE）
			Duel.Damage(1-tp,atk,REASON_EFFECT)
		end
	end
end
-- 定义③效果对象过滤函数filter：筛选「急袭猛禽」（0xba）字段的超量怪兽
function s.filter(c)
	return c:IsSetCard(0xba) and c:IsType(TYPE_MONSTER) and c:IsType(TYPE_XYZ)
end
-- 定义③效果cost函数：检查本回合尚未复制过效果（flag）且可取除3个超量素材，执行取除3个素材并登记回合结束重置的flag
function s.copycost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:GetFlagEffect(id)==0 and c:CheckRemoveOverlayCard(tp,3,REASON_COST) end
	c:RemoveOverlayCard(tp,3,3,REASON_COST)
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- 定义③效果target函数：检查并让玩家选择自己墓地1只符合filter条件的「急袭猛禽」超量怪兽作为效果对象
function s.copytg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.filter(chkc) end
	-- 发动条件检查（chk==0）：确认自己墓地存在至少1只可成为对象的「急袭猛禽」超量怪兽
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己发送选择提示：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己墓地选择1只「急袭猛禽」超量怪兽作为当前连锁的效果对象
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil)
end
-- 定义③效果operation函数：确认自身与对象均仍与效果有联系且自身为表侧表示后，复制该对象的全部效果直到结束阶段
function s.copyop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的第一个效果对象tc
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and c:IsFaceup() and tc:IsRelateToEffect(e) then
		local code=tc:GetOriginalCode()
		local cid=c:CopyEffect(code,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,1)
	end
end
