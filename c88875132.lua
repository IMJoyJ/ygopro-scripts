--爆走軌道フライング・ペガサス
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合，以「爆走轨道 冲天飞马」以外的自己墓地1只机械族·地属性怪兽为对象才能发动。那只怪兽效果无效守备表示特殊召唤。
-- ②：以自己场上1只其他的表侧表示怪兽为对象才能发动（这个效果发动的回合，自己不用超量怪兽不能攻击宣言）。那只怪兽和这张卡之内的1只的等级变成和另1只的等级相同。
function c88875132.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤的场合，以「爆走轨道 冲天飞马」以外的自己墓地1只机械族·地属性怪兽为对象才能发动。那只怪兽效果无效守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(88875132,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,88875132)
	e1:SetTarget(c88875132.sptg)
	e1:SetOperation(c88875132.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：以自己场上1只其他的表侧表示怪兽为对象才能发动（这个效果发动的回合，自己不用超量怪兽不能攻击宣言）。那只怪兽和这张卡之内的1只的等级变成和另1只的等级相同。（【脚本缺陷 YGO304】lvtg 的 if chkc then 分支漏写了 chkc:IsControler(tp) 与 chkc~=c，详见第86行）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(88875132,1))
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,88875133)
	e3:SetCost(c88875132.lvcost)
	e3:SetTarget(c88875132.lvtg)
	e3:SetOperation(c88875132.lvop)
	c:RegisterEffect(e3)
	-- 注册自定义行动计数器：监听玩家本回合是否用超量怪兽以外的怪兽进行过攻击宣言，用于②效果的誓约限制校验
	Duel.AddCustomActivityCounter(88875132,ACTIVITY_ATTACK,c88875132.counterfilter)
end
-- 计数器过滤函数：返回 true 表示超量怪兽（不计入限制），非超量怪兽攻击时会触发计数
function c88875132.counterfilter(c)
	return c:IsType(TYPE_XYZ)
end
-- 效果①的目标过滤函数：筛选「爆走轨道 冲天飞马」以外的地属性·机械族且可表侧守备表示特殊召唤的怪兽
function c88875132.spfilter(c,e,tp)
	return c:IsAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_MACHINE) and not c:IsCode(88875132)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 效果①的目标函数：检查自己墓地是否存在符合条件的怪兽且自己主怪兽区有空位
function c88875132.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c88875132.spfilter(chkc,e,tp) end
	-- 检查自己墓地是否存在至少1只符合条件的地属性·机械族怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(c88875132.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		-- 且检查自己主要怪兽区是否存在至少1个空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	-- 向玩家显示选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只符合条件的机械族·地属性怪兽作为对象
	local g=Duel.SelectTarget(tp,c88875132.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记操作信息：即将特殊召唤所选的对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果①的处理函数：若对象有效则分步以表侧守备表示特殊召唤，并赋予效果无效状态，最后完成特殊召唤
function c88875132.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的墓地对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认对象卡仍与效果保持联系，并执行分步表侧守备表示特殊召唤
	if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
		-- 那只怪兽效果无效（注册EFFECT_DISABLE使其效果无效）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 那只怪兽效果无效（注册EFFECT_DISABLE_EFFECT使其发动的效果无效，并设置RESET_TURN_SET在变里侧时重置）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
	-- 完成分步特殊召唤流程（触发召唤成功相关时点与刷新状态）
	Duel.SpecialSummonComplete()
end
-- 效果②的发动代价函数：检查本回合非超量怪兽未曾攻击宣言，并注册本回合自己非超量怪兽不能攻击宣言的誓约效果
function c88875132.lvcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合自己非超量怪兽的攻击计数是否为0（即本回合未用非超量怪兽攻击宣言过）
	if chk==0 then return Duel.GetCustomActivityCount(88875132,tp,ACTIVITY_ATTACK)==0 end
	-- （这个效果发动的回合，自己不用超量怪兽不能攻击宣言）。（包含注册誓约效果及②效果的等级变更目标/处理逻辑）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_OATH)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c88875132.atktg)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将“本回合非超量怪兽不能攻击宣言”的誓约效果注册给控制者 tp
	Duel.RegisterEffect(e1,tp)
end
-- 攻击限制过滤函数：限制范围为非超量怪兽
function c88875132.atktg(e,c)
	return not c:IsType(TYPE_XYZ)
end
-- 效果②的目标过滤函数：筛选表侧表示、拥有等级（1星以上）且当前等级与这张卡不同的怪兽
function c88875132.lvfilter(c,lv)
	return c:IsFaceup() and c:IsLevelAbove(1) and not c:IsLevel(lv)
end
-- 效果②的目标函数：获取自身等级，选择自己场上除自身外1只等级不同的表侧表示怪兽为对象（【脚本缺陷 YGO304】if chkc then 漏写 chkc:IsControler(tp) 且漏写 chkc~=c，详见第86行）
function c88875132.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	local lv=c:GetLevel()
	-- 【真实缺陷 / YGO304】对象转移校验 `if chkc then` 缺少 `chkc:IsControler(tp)`（并且同时缺少排除自身的 `chkc~=c`）。错误原因：卡文规定为“自己场上1只其他的表侧表示怪兽”，同函数内 Duel.IsExistingTarget 与 Duel.SelectTarget 也都限定了自己场地 (tp, LOCATION_MZONE, 0, ..., c, lv)，但此处未校验控制者与排除自身。实际影响：若触发对象转移/重选机制，目标可能被合法转移到对方怪兽或自身。正确写法：`if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc~=c and c88875132.lvfilter(chkc,lv) end`。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c88875132.lvfilter(chkc,lv) end
	-- 检查自身当前拥有等级（>0），且自己怪兽区存在至少1只除自身外的表侧表示、等级不同的怪兽
	if chk==0 then return lv>0 and Duel.IsExistingTarget(c88875132.lvfilter,tp,LOCATION_MZONE,0,1,c,lv) end
	-- 向玩家显示选择提示：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己怪兽区选择1只除自身外且等级不同的表侧表示怪兽作为对象
	Duel.SelectTarget(tp,c88875132.lvfilter,tp,LOCATION_MZONE,0,1,1,c,lv)
end
-- 效果②的处理函数：确认自身与对象都在场上表侧表示且等级不同时，由玩家从中选1只作为基准等级怪兽，将另1只的等级改为与其相同
function c88875132.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsFaceup() and c:IsRelateToEffect(e)
		and tc:IsFaceup() and tc:IsRelateToEffect(e) and not tc:IsLevel(c:GetLevel()) then
		local g=Group.FromCards(c,tc)
		-- 向玩家显示选择提示：请选择拥有目标等级的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(88875132,2))  --"请选择拥有目标等级的怪兽"
		local sg=g:Select(tp,1,1,nil)
		local tc=sg:GetFirst()
		g:RemoveCard(tc)
		-- 那只怪兽和这张卡之内的1只的等级变成和另1只的等级相同。
		local e1=Effect.CreateEffect(c)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(tc:GetLevel())
		g:GetFirst():RegisterEffect(e1)
	end
end
