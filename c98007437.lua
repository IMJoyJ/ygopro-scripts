--鎧騎士竜－ナイト・アームド・ドラゴン－
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：自己把5星以上的龙族怪兽特殊召唤的场合才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡特殊召唤的场合才能发动。这张卡的属性·等级变成和自己的除外状态的1只龙族怪兽相同。
-- ③：这张卡被送去墓地的场合，以自己场上1只龙族怪兽为对象才能发动（双方不能对应这个效果的发动把效果发动）。那只怪兽的攻击力上升1000。
local s,id,o=GetID()
-- 注册卡片全部效果：e1（①手卡特殊召唤）、e2（②特殊召唤时变更属性与等级）、e3（③送去墓地时提升龙族攻击力），分别设置各1回合1次的同名卡发动次数限制
function s.initial_effect(c)
	-- ①：自己把5星以上的龙族怪兽特殊召唤的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"手卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡特殊召唤的场合才能发动。这张卡的属性·等级变成和自己的除外状态的1只龙族怪兽相同。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"属性等级变化"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.raattg)
	e2:SetOperation(s.raatop)
	c:RegisterEffect(e2)
	-- ③：这张卡被送去墓地的场合，以自己场上1只龙族怪兽为对象才能发动（双方不能对应这个效果的发动把效果发动）。那只怪兽的攻击力上升1000。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"攻击力上升"
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetTarget(s.atktg)
	e3:SetOperation(s.atkop)
	c:RegisterEffect(e3)
end
-- 定义①效果的事件筛选函数 spfilter：由自己（tp）特殊召唤的、龙族、等级5以上且为表侧表示的怪兽
function s.spfilter(c,tp)
	return c:IsSummonPlayer(tp) and c:IsRace(RACE_DRAGON) and c:IsLevelAbove(5) and c:IsFaceup()
end
-- 定义①效果的发动条件 spcon：检查本次特殊召唤事件组 eg 中是否存在至少1只满足 spfilter 的怪兽
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.spfilter,1,nil,tp)
end
-- 定义①效果的 target 函数 sptg：发动检测时检查自己主要怪兽区有空位且此卡可从手卡特殊召唤，并登记特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查自己主要怪兽区是否存在至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记当前连锁的操作信息：预计特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数 spop：若此卡仍与效果关联，则将其以表侧表示从手卡特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果的参照怪兽筛选函数 raatfilter：自己除外区表侧表示的龙族怪兽，且属性或等级与此卡 ec 不同。【缺陷提示】未排除无等级的超量/连接怪兽（详见第61行诊断）
function s.raatfilter(c,ec)
	return c:IsFaceupEx() and c:IsRace(RACE_DRAGON)
		and (not c:IsAttribute(ec:GetAttribute())
		-- 【真实缺陷 / YGO357】Card.IsLevel() 对无等级的超量/连接怪兽（get_level() 为 0）会返回 false，因此 `not c:IsLevel(ec:GetLevel())` 对无等级龙族怪兽会错误求值为 true。影响：自己除外区仅有超量/连接龙族怪兽时也能误发动②效果，且选中后 tc:GetLevel() 返回 0 会把此卡等级错误改为 0。正确思路：在 s.raatfilter 中补加 `c:IsLevelAbove(1)` 检查（确认参照怪兽具有有效等级）。
		or not c:IsLevel(ec:GetLevel()))
end
-- 定义②效果的 target 函数 raattg：发动检测时检查自己除外区是否存在至少1只满足 raatfilter 的怪兽
function s.raattg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动条件检测：检查自己除外区是否存在至少1只满足 raatfilter 的表侧表示龙族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.raatfilter,tp,LOCATION_REMOVED,0,1,nil,c) end
end
-- 定义②效果的处理函数 raatop：若此卡与效果关联且表侧表示，从自己除外区选1只满足 raatfilter 的怪兽并提示对象，然后将此卡的等级与属性变更为与该怪兽相同（离场或效果无效时重置）
function s.raatop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认此卡仍与效果关联、处于表侧表示，且自己除外区仍存在满足 raatfilter 的怪兽
	if c:IsRelateToEffect(e) and c:IsFaceup() and Duel.IsExistingMatchingCard(s.raatfilter,tp,LOCATION_REMOVED,0,1,nil,c) then
		-- 向自己发送选择提示：请选择表侧表示的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		-- 让玩家从自己除外区选择1只满足 raatfilter 的表侧表示龙族怪兽
		local tg=Duel.SelectMatchingCard(tp,s.raatfilter,tp,LOCATION_REMOVED,0,1,1,nil,c)
		if tg:GetCount()>0 then
			-- 对所选的除外区怪兽组 tg 显示被选为对象的视觉提示（不取对象效果的广义选择）
			Duel.HintSelection(tg)
			local tc=tg:GetFirst()
			-- 这张卡的等级变成和那只怪兽相同（通过 EFFECT_CHANGE_LEVEL 赋予自身，离场/变里侧/效果无效时重置；同时通过 e2 克隆将属性也变更为相同）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CHANGE_LEVEL)
			e1:SetValue(tc:GetLevel())
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			c:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_CHANGE_ATTRIBUTE)
			e2:SetValue(tc:GetAttribute())
			c:RegisterEffect(e2)
		end
	end
end
-- 定义③效果的取对象筛选函数 atkfilter2：表侧表示的龙族怪兽
function s.atkfilter2(c)
	return c:IsFaceup() and c:IsRace(RACE_DRAGON)
end
-- 定义③效果的 target 函数 atktg：从自己场上选择1只表侧表示龙族怪兽作为对象，并设置双方不能对应此效果发动连锁（Duel.SetChainLimit）
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.atkfilter2(chkc) end
	-- 发动条件检测：检查自己主要怪兽区是否存在至少1只表侧表示的龙族怪兽作为对象
	if chk==0 then return Duel.IsExistingTarget(s.atkfilter2,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己发送选择提示：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己主要怪兽区选择1只表侧表示的龙族怪兽设为当前连锁对象
	Duel.SelectTarget(tp,s.atkfilter2,tp,LOCATION_MZONE,0,1,1,nil)
	-- 限制连锁：使用 aux.FALSE 使双方不能对应这个效果的发动把任何效果发动
	Duel.SetChainLimit(aux.FALSE)
end
-- 定义③效果的处理函数 atkop：获取对象怪兽 tc，若仍为表侧表示且与效果关联，则给其附加攻击力上升1000的单体效果
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象怪兽 tc
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 那只怪兽的攻击力上升1000（给目标怪兽附加 EFFECT_UPDATE_ATTACK，数值为 1000，离场或变里侧时重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(1000)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
