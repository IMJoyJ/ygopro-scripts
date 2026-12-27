--大霊峰相剣門
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己墓地1只「相剑」怪兽为对象才能发动（自己场上有同调怪兽存在的场合，也能作为代替以1只幻龙族怪兽为对象）。那只怪兽特殊召唤。
-- ②：这张卡被除外的场合，以自己场上1只「相剑」怪兽或者幻龙族怪兽为对象才能发动。那只怪兽的等级直到回合结束时上升或者下降1星。
function c93850690.initial_effect(c)
	-- ①：以自己墓地1只「相剑」怪兽为对象才能发动（自己场上有同调怪兽存在的场合，也能作为代替以1只幻龙族怪兽为对象）。那只怪兽特殊召唤。（这个卡名的①②的效果1回合各能使用1次。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(93850690,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,93850690)
	e1:SetTarget(c93850690.target)
	e1:SetOperation(c93850690.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡被除外的场合，以自己场上1只「相剑」怪兽或者幻龙族怪兽为对象才能发动。那只怪兽的等级直到回合结束时上升或者下降1星。（注：lvtg的chkc分支缺少chkc:IsControler(tp)校验，详见第53行注释）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(93850690,1))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_REMOVE)
	e2:SetCountLimit(1,93850691)
	e2:SetTarget(c93850690.lvtg)
	e2:SetOperation(c93850690.lvop)
	c:RegisterEffect(e2)
end
-- 过滤条件：是怪兽、可以被当前效果特殊召唤，且满足（自己场上有表侧同调怪兽时为幻龙族）或者是「相剑」卡
function c93850690.spfilter(c,e,tp,check)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and ((check and c:IsRace(RACE_WYRM)) or c:IsSetCard(0x16b))
end
-- 过滤条件：表侧表示的同调怪兽
function c93850690.checkfilter(c)
	return c:IsType(TYPE_SYNCHRO) and c:IsFaceup()
end
-- 效果①的发动检测与目标选择函数：先检查自己场上是否有表侧表示同调怪兽，再执行chkc对象合法性校验和chk==0发动条件检测
function c93850690.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 检查自己场上是否存在至少1只表侧表示的同调怪兽，用于决定能否将墓地幻龙族怪兽作为代替对象
	local check=Duel.IsExistingMatchingCard(c93850690.checkfilter,tp,LOCATION_MZONE,0,1,nil)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c93850690.spfilter(chkc,e,tp,check) end
	-- 发动条件检测：检查自己主要怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检测：检查自己墓地是否存在至少1只满足spfilter条件、可成为效果对象的怪兽
		and Duel.IsExistingTarget(c93850690.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp,check) end
	-- 提示控制者选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者从自己墓地选择1只满足spfilter条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c93850690.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,check)
	-- 声明当前连锁的操作信息：将选中的1只对象怪兽特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果①的处理函数：获取对象怪兽，若仍与本效果关联则将其表侧表示特殊召唤到自己场上
function c93850690.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤条件：「相剑」卡或幻龙族怪兽，且为表侧表示并拥有等级（等级大于0）
function c93850690.lvfilter(c)
	return (c:IsSetCard(0x16b) or (c:IsType(TYPE_MONSTER) and c:IsRace(RACE_WYRM))) and c:IsFaceup() and c:GetLevel()>0
end
-- 效果②的目标选择与发动检测函数（注：第53行chkc分支缺少控制者校验，见对应注释）
function c93850690.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷 YGO304】对象转移校验缺少chkc:IsControler(tp)限定：同函数第54/56行均仅限自己场上(LOCATION_MZONE,0)且卡文写明「自己场上1只」，但chkc分支仅检查了位于怪兽区并满足lvfilter，若发生对象转移效果可能错误放行对方场上的「相剑」或幻龙族怪兽；正确做法应补充 and chkc:IsControler(tp)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c93850690.lvfilter(chkc) end
	-- 发动条件检测：检查自己场上是否存在至少1只满足lvfilter条件、可成为效果对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(c93850690.lvfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示控制者选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让控制者从自己场上选择1只满足lvfilter条件的怪兽作为效果对象
	Duel.SelectTarget(tp,c93850690.lvfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果②的处理函数：若对象仍关联且表侧表示，让控制者选择上升或下降1星（等级1时只能选上升），并施加直到回合结束的等级变化效果
function c93850690.lvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local sel=0
		local lvl=1
		if tc:IsLevel(1) then
			-- 对象等级为1时无法下降，仅提供「等级上升」选项
			sel=Duel.SelectOption(tp,aux.Stringid(93850690,2))  --"等级上升"
		else
			-- 对象等级大于1时，提供「等级上升」和「等级下降」两个选项供控制者选择
			sel=Duel.SelectOption(tp,aux.Stringid(93850690,2),aux.Stringid(93850690,3))  --"等级上升/等级下降"
		end
		if sel==1 then
			lvl=-1
		end
		-- 那只怪兽的等级直到回合结束时上升或者下降1星。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetValue(lvl)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
