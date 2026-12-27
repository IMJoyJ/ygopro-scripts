--ダイノルフィア・ステルスベギア
-- 效果：
-- 卡名不同的「恐啡肽狂龙」怪兽×2
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：只要自己基本分是2000以下，自己为让「恐啡肽狂龙」怪兽的效果以及陷阱卡发动而支付的基本分变成不需要。
-- ②：对方把怪兽的效果发动时才能发动。给与对方那只怪兽的原本攻击力数值的伤害。
-- ③：这张卡被战斗·效果破坏的场合才能发动。从自己墓地选1只4星以下的「恐啡肽狂龙」怪兽特殊召唤。
function c74936480.initial_effect(c)
	c:EnableReviveLimit()
	-- 为自身添加融合召唤手续：指定融合素材为2只满足 ffilter 条件（卡名不同的「恐啡肽狂龙」怪兽）的怪兽。
	aux.AddFusionProcFunRep(c,c74936480.ffilter,2,true)
	-- ①：只要自己基本分是2000以下，自己为让「恐啡肽狂龙」怪兽的效果以及陷阱卡发动而支付的基本分变成不需要。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_LPCOST_CHANGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(1,0)
	e1:SetValue(c74936480.costchange)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：对方把怪兽的效果发动时才能发动。给与对方那只怪兽的原本攻击力数值的伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,74936480)
	e2:SetCondition(c74936480.damcon)
	e2:SetTarget(c74936480.damtg)
	e2:SetOperation(c74936480.damop)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次。③：这张卡被战斗·效果破坏的场合才能发动。从自己墓地选1只4星以下的「恐啡肽狂龙」怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,74936481)
	e3:SetCondition(c74936480.spcon)
	e3:SetTarget(c74936480.sptg)
	e3:SetOperation(c74936480.spop)
	c:RegisterEffect(e3)
end
-- 定义融合素材过滤函数：卡片作为融合素材时须属于「恐啡肽狂龙」（0x173）字段，且不能与已选素材具有相同融合卡名。
function c74936480.ffilter(c,fc,sub,mg,sg)
	return c:IsFusionSetCard(0x173) and (not sg or not sg:IsExists(Card.IsFusionCode,1,c,c:GetFusionCode()))
end
-- ①效果数值修改回调函数：当己方基本分在2000以下且连锁发动的是「恐啡肽狂龙」怪兽的效果或陷阱卡的发动时，将需支付的基本分代价改为0，否则保持原值。
function c74936480.costchange(e,re,rp,val)
	-- 判定己方当前基本分是否不超过2000且存在关联效果对象 re。
	if Duel.GetLP(e:GetHandlerPlayer())<=2000 and re
		and (re:GetHandler():IsSetCard(0x173) and re:IsActiveType(TYPE_MONSTER)
			or re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetHandler():IsType(TYPE_TRAP)) then
		return 0
	else return val end
end
-- ②效果发动条件函数：判定对方是否发动了怪兽效果。
function c74936480.damcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- [低风险/实质误报/YGO104] 虽触发静态规则 YGO104（建议使用 rp==1-tp 而非 rp~=tp），但本效果监听的是 EVENT_CHAINING；经核查 ocgcore/processor.cpp:4286，raise_event 传入的 rp 为 clit.triggering_player，仅可能为玩家0或1，不会是 PLAYER_NONE，故实际运行与 rp==1-tp 等价。不过改写为 rp==1-tp 确实是更严谨、避免误读的编码风格。
	return rp~=tp and re:IsActiveType(TYPE_MONSTER)
end
-- ②效果发动检查函数：获取发动连锁怪兽的原本攻击力，确认其大于0（符合官方 FAQ 对原本攻击力非0的限制）并登记效果伤害操作信息。
function c74936480.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local rc=re:GetHandler()
	local atk=rc:GetBaseAttack()
	if chk==0 then return atk>0 end
	-- 登记当前连锁预计对对方造成该怪兽原本攻击力数值的效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,atk)
end
-- ②效果处理函数：再次获取对方发动连锁那只怪兽的原本攻击力，并给与对方该数值的效果伤害。
function c74936480.damop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	local atk=rc:GetBaseAttack()
	-- 以效果伤害方式扣除对方等同于该怪兽原本攻击力数值的基本分。
	Duel.Damage(1-tp,atk,REASON_EFFECT)
end
-- ③效果发动条件函数：确认这张卡被破坏的原因包含效果破坏或战斗破坏。
function c74936480.spcon(e,tp,eg,ep,ev,re,r,rp)
	return bit.band(r,REASON_EFFECT+REASON_BATTLE)~=0
end
-- 定义③效果苏生目标筛选函数：须为「恐啡肽狂龙」（0x173）字段、等级4以下且可被特殊召唤的怪兽。
function c74936480.spfilter(c,e,tp)
	return c:IsSetCard(0x173) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果发动检查函数：检查己方怪兽区有空位且墓地存在满足条件的4星以下「恐啡肽狂龙」怪兽。
function c74936480.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方主要怪兽区是否至少存在1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方墓地是否存在至少1只可特殊召唤的4星以下「恐啡肽狂龙」怪兽。
		and Duel.IsExistingMatchingCard(c74936480.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记当前连锁预计从己方墓地特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- ③效果处理函数：确认己方怪兽区仍有空位后，不取对象地从己方墓地选1只4星以下「恐啡肽狂龙」怪兽表侧特殊召唤。
function c74936480.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查己方主要怪兽区是否仍有空位，没有则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向己方发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方从墓地选择1只4星以下且可特殊召唤的「恐啡肽狂龙」怪兽。
	local g=Duel.SelectMatchingCard(tp,c74936480.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽表侧特殊召唤到己方怪兽区。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
