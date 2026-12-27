--マドルチェ・プティンセスール
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己墓地没有怪兽存在的场合才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡特殊召唤的场合才能发动。从手卡·卡组把「魔偶甜点·布丁妹公主」以外的1只「魔偶甜点」怪兽特殊召唤。那只怪兽的等级下降1星。这个回合，自己不是「魔偶甜点」怪兽不能特殊召唤。
-- ③：这张卡被对方破坏送去墓地的场合发动。这张卡回到卡组。
function c77848740.initial_effect(c)
	-- ①：自己墓地没有怪兽存在的场合才能发动。这张卡从手卡特殊召唤。（同时设置这个卡名的①效果1回合1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(77848740,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,77848740)
	e1:SetCondition(c77848740.spcon1)
	e1:SetTarget(c77848740.sptg1)
	e1:SetOperation(c77848740.spop1)
	c:RegisterEffect(e1)
	-- ②：这张卡特殊召唤的场合才能发动。从手卡·卡组把「魔偶甜点·布丁妹公主」以外的1只「魔偶甜点」怪兽特殊召唤。那只怪兽的等级下降1星。这个回合，自己不是「魔偶甜点」怪兽不能特殊召唤。（同时设置这个卡名的②效果1回合1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(77848740,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,77848741)
	e2:SetTarget(c77848740.sptg2)
	e2:SetOperation(c77848740.spop2)
	c:RegisterEffect(e2)
	-- ③：这张卡被对方破坏送去墓地的场合发动。这张卡回到卡组。（注：SetDescription复用了索引0，不影响墓地必发效果结算）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(77848740,0))
	e3:SetCategory(CATEGORY_TODECK)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(c77848740.retcon)
	e3:SetTarget(c77848740.rettg)
	e3:SetOperation(c77848740.retop)
	c:RegisterEffect(e3)
end
-- 定义①效果的发动条件函数spcon1：检查自己墓地是否不存在怪兽卡
function c77848740.spcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己墓地存在任意1张怪兽卡则条件不满足，返回false
	return not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_GRAVE,0,1,nil,TYPE_MONSTER)
end
-- 定义①效果的发动目标与校验函数sptg1：确认主要怪兽区有空位且自身可被特殊召唤，并设置操作信息
function c77848740.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测（chk==0）时检查自己主要怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记连锁操作信息：将自身（1张）特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数spop1：若自身仍与效果有联系，则以表侧表示特殊召唤到自己场上
function c77848740.spop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡特殊召唤到自己场上（表侧表示）
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果的过滤函数spfilter2：筛选「魔偶甜点」怪兽、卡名不为「魔偶甜点·布丁妹公主」且可被特殊召唤的卡
function c77848740.spfilter2(c,e,tp)
	return c:IsSetCard(0x71) and not c:IsCode(77848740) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果的发动目标与校验函数sptg2：确认主要怪兽区有空位且手卡·卡组存在满足spfilter2的怪兽
function c77848740.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测（chk==0）时检查自己主要怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并检查自己卡组·手卡是否存在至少1只满足spfilter2条件的「魔偶甜点」怪兽
		and Duel.IsExistingMatchingCard(c77848740.spfilter2,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记连锁操作信息：从自己卡组·手卡特殊召唤1只怪兽（对象处理时确定）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_HAND)
end
-- 定义②效果的处理函数spop2：从手卡·卡组选1只「魔偶甜点」怪兽特殊召唤并降1星，最后施加本回合「魔偶甜点」特召自肃。【真实缺陷YGO356】：第61行顶层早退return会跳过尾部e2回合自肃的注册，导致怪兽区满未特召时自肃漏适用
function c77848740.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实脚本缺陷 / YGO356】：此处顶层早退 return 会直接跳过函数尾部无条件的回合自肃 Duel.RegisterEffect(e2,tp)。按OCG规则，即使结算时因怪兽区已满无法特殊召唤，只要②效果发动未被无效，本回合不是「魔偶甜点」怪兽不能特殊召唤的限制仍应适用。应改为 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then ... end 包裹前半段特召与降星逻辑，使自肃始终执行
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家发送选择要特殊召唤的怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在卡组·手卡中选择1只满足spfilter2条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c77848740.spfilter2,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,e,tp)
	-- 若成功选择了卡并且特殊召唤到自己场上（表侧表示）成功，则进入降星处理
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
		local tc=g:GetFirst()
		-- 那只怪兽的等级下降1星。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(-1)
		tc:RegisterEffect(e1)
	end
	-- 这个回合，自己不是「魔偶甜点」怪兽不能特殊召唤。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetReset(RESET_PHASE+PHASE_END)
	e2:SetTargetRange(1,0)
	e2:SetTarget(c77848740.splimit)
	-- 将本回合只能特殊召唤「魔偶甜点」怪兽的自肃效果注册到自己玩家（受第61行早退缺陷影响，区满时会漏注册）
	Duel.RegisterEffect(e2,tp)
end
-- 定义自肃过滤函数splimit：禁止特殊召唤卡名字段不含0x71（「魔偶甜点」）的怪兽
function c77848740.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0x71)
end
-- 定义③效果的发动条件函数retcon：检查这张卡是否因对方原因被破坏且此前由自己控制
function c77848740.retcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_DESTROY) and e:GetHandler():GetReasonPlayer()==1-tp
		and e:GetHandler():IsPreviousControler(tp)
end
-- 定义③效果的发动目标与校验函数rettg：必发效果发动检测恒返回true，并登记自身回卡组的操作信息
function c77848740.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记连锁操作信息：将这张卡（1张）返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
end
-- 定义③效果的处理函数retop：若这张卡仍与效果有联系，则回到卡组并洗牌
function c77848740.retop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 将这张卡回到持有者卡组并洗切
		Duel.SendtoDeck(e:GetHandler(),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
