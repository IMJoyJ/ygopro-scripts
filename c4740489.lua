--マグネット・フィールド
-- 效果：
-- 「磁力场」的①的效果1回合只能使用1次。
-- ①：自己场上有4星以下的岩石族·地属性怪兽存在的场合，以自己墓地1只4星以下的「磁石战士」怪兽为对象才能把这个效果发动。那只怪兽特殊召唤。
-- ②：1回合1次，和自己的岩石族·地属性怪兽的战斗没让对方怪兽被破坏的伤害步骤结束时才能发动。那只对方怪兽回到持有者手卡。
function c4740489.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己场上有4星以下的岩石族·地属性怪兽存在的场合，以自己墓地1只4星以下的「磁石战士」怪兽为对象才能把这个效果发动。那只怪兽特殊召唤。（「磁力场」的①的效果1回合只能使用1次。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(4740489,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1,4740489)
	e2:SetCondition(c4740489.spcon)
	e2:SetTarget(c4740489.sptg)
	e2:SetOperation(c4740489.spop)
	c:RegisterEffect(e2)
	-- ②：1回合1次，和自己的岩石族·地属性怪兽的战斗没让对方怪兽被破坏的伤害步骤结束时才能发动。那只对方怪兽回到持有者手卡。[真实缺陷/YGO402] e3未调用SetCategory(CATEGORY_TOHAND)，导致依赖回手分类的效果检测无法识别。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(4740489,1))
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DAMAGE_STEP_END)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c4740489.atcon)
	e3:SetOperation(c4740489.atop)
	c:RegisterEffect(e3)
end
-- ①条件过滤函数：筛选表侧表示、4星以下、岩石族且地属性的怪兽。
function c4740489.cfilter(c)
	return c:IsFaceup() and c:IsLevelBelow(4) and c:IsRace(RACE_ROCK) and c:IsAttribute(ATTRIBUTE_EARTH)
end
-- ①发动条件函数：检查自己怪兽区是否存在满足cfilter条件的怪兽。
function c4740489.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域是否存在至少1只表侧表示的4星以下岩石族·地属性怪兽。
	return Duel.IsExistingMatchingCard(c4740489.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ①苏生对象过滤函数：筛选卡名含有「磁石战士」（0x2066）、4星以下且可被特殊召唤的怪兽。
function c4740489.spfilter(c,e,tp)
	return c:IsSetCard(0x2066) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①发动目标函数：检查自己怪兽区空位及墓地合法对象，选择1只并设置特殊召唤操作信息。
function c4740489.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c4740489.spfilter(chkc,e,tp) end
	-- 发动检查：确认自己怪兽区域至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动检查：确认自己墓地存在至少1只符合spfilter条件的「磁石战士」怪兽。
		and Duel.IsExistingTarget(c4740489.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向发动者tp发送提示，要求选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动者tp从自己墓地选择1只符合spfilter条件的「磁石战士」怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c4740489.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息：特殊召唤所选对象怪兽g（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果处理函数：若目标怪兽仍与效果关联，则将其表侧表示特殊召唤到自己场上。
function c4740489.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次发动所指定的苏生对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽tc以表侧表示特殊召唤到自己怪兽区域。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②发动条件函数：获取己方与对方的战斗怪兽，确认己方怪兽为岩石族·地属性且对方怪兽未被破坏（仍在场且与战斗关联），并将对方怪兽存入LabelObject。
function c4740489.atcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前战斗中己方控制者tp的怪兽a和对方战斗怪兽d。
	local a,d=Duel.GetBattleMonster(tp)
	if not a or not d then return false end
	e:SetLabelObject(d)
	return a:IsRace(RACE_ROCK) and a:IsAttribute(ATTRIBUTE_EARTH)
		and d:IsRelateToBattle() and d:IsOnField()
end
-- ②效果处理函数：取出LabelObject保存的对方战斗怪兽，若仍与战斗关联则将其返回持有者手卡。
function c4740489.atop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject()
	if tc:IsRelateToBattle() then
		-- 以效果将对方战斗怪兽tc返回持有者手卡。[真实缺陷/YGO402] 对应效果e3未设置e3:SetCategory(CATEGORY_TOHAND)，导致依赖CATEGORY_TOHAND分类的效果检测无法识别此回手效果，应补充SetCategory(CATEGORY_TOHAND)。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
