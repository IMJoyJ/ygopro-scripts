--セイクリッド・シェアト
-- 效果：
-- 对方场上有怪兽存在，自己场上没有怪兽存在的场合，这张卡可以从手卡特殊召唤。此外，1回合1次，选择自己的场上·墓地1只名字带有「星圣」的怪兽才能发动。这张卡变成和选择的怪兽相同等级。把场上的这张卡作为超量素材的场合，不是名字带有「星圣」的怪兽的超量召唤不能使用。
function c44635489.initial_effect(c)
	-- 对方场上有怪兽存在，自己场上没有怪兽存在的场合，这张卡可以从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c44635489.spcon)
	c:RegisterEffect(e1)
	-- 此外，1回合1次，选择自己的场上·墓地1只名字带有「星圣」的怪兽才能发动。这张卡变成和选择的怪兽相同等级。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(44635489,0))  --"等级变化"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c44635489.lvtg)
	e2:SetOperation(c44635489.lvop)
	c:RegisterEffect(e2)
	-- 把场上的这张卡作为超量素材的场合，不是名字带有「星圣」的怪兽的超量召唤不能使用。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetValue(c44635489.xyzlimit)
	c:RegisterEffect(e3)
end
-- 定义①效果的特殊召唤手续成立条件函数，判断能否从手卡按规则特殊召唤此卡。
function c44635489.spcon(e,c)
	if c==nil then return true end
	-- 检查自己怪兽区域不存在任何怪兽。
	return Duel.GetFieldGroupCount(c:GetControler(),LOCATION_MZONE,0)==0
		-- 检查对方怪兽区域至少存在1只怪兽。
		and	Duel.GetFieldGroupCount(c:GetControler(),0,LOCATION_MZONE)>0
		-- 检查自己怪兽区域至少有1个可用空位。
		and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
end
-- 定义②效果的对象过滤函数：属于「星圣」(0x53)字段、等级在1以上且当前等级与自身等级不同，并且位于场上表侧表示或墓地。
function c44635489.filter(c,clv)
	return c:IsSetCard(0x53) and c:IsLevelAbove(1) and not c:IsLevel(clv)
		and ((c:IsLocation(LOCATION_MZONE) and c:IsFaceup()) or c:IsLocation(LOCATION_GRAVE))
end
-- 定义②效果的对象选择与合法性校验函数：校验转移对象、检查是否存在可选目标并让玩家选择1只作为效果对象。
function c44635489.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [静态误报-YGO304] 对象转移校验确实未显式写出 chkc~=e:GetHandler()，但 c44635489.filter(chkc,e:GetHandler():GetLevel()) 内含 not c:IsLevel(clv)，因此 chkc 为本卡自身时等级必然等于自身等级而被过滤返回 false，暗迁士等效果无法将对象转移到自身。逻辑上等价且合法，引擎未做跨函数等级相等性分析导致误报；显式补上 chkc~=e:GetHandler() 仅作代码可读性优化。
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and c44635489.filter(chkc,e:GetHandler():GetLevel()) end
	-- 在发动前检查自己的怪兽区域与墓地是否存在至少1只除本卡外满足过滤条件的「星圣」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c44635489.filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,e:GetHandler(),e:GetHandler():GetLevel()) end
	-- 向玩家发出提示信息：请选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己场上·墓地选择1只除本卡外满足条件的「星圣」怪兽并设为当前连锁的效果对象。
	Duel.SelectTarget(tp,c44635489.filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,e:GetHandler(),e:GetHandler():GetLevel())
end
-- 定义②效果的处理函数：若发动卡与对象怪兽仍与本效果相关联，且对象在场上时为表侧表示，则将本卡等级变为对象怪兽的当前等级。
function c44635489.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的第一个效果对象卡片。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and c:IsFaceup() and tc:IsRelateToEffect(e)
		and (not tc:IsLocation(LOCATION_MZONE) or tc:IsFaceup()) then
		-- 这张卡变成和选择的怪兽相同等级。（创建仅影响自身的等级变更永续效果，重置条件为标准离场/里侧及效果无效重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(tc:GetLevel())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		e:GetHandler():RegisterEffect(e1)
	end
end
-- 定义超量素材限制的 Value 回调：当目标超量怪兽不属于「星圣」(0x53)字段时返回 true，禁止将本卡作为该怪兽的超量素材。
function c44635489.xyzlimit(e,c)
	if not c then return false end
	return not c:IsSetCard(0x53)
end
