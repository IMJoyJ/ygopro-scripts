--アマゾネス王女
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡的卡名只要在场上·墓地存在当作「亚马逊女王」使用。
-- ②：这张卡召唤·特殊召唤成功的场合才能发动。从卡组把1张「亚马逊」魔法·陷阱卡加入手卡。
-- ③：这张卡的攻击宣言时，把这张卡以外的自己的手卡·场上1张卡送去墓地才能发动。从卡组把「亚马逊王女」以外的1只「亚马逊」怪兽守备表示特殊召唤。
function c84539520.initial_effect(c)
	-- ①：这张卡的卡名只要在场上·墓地存在当作「亚马逊女王」(15951532)使用。
	aux.EnableChangeCode(c,15951532,LOCATION_MZONE+LOCATION_GRAVE)
	-- ②：这张卡召唤·特殊召唤成功的场合才能发动。从卡组把1张「亚马逊」魔法·陷阱卡加入手卡。（这个卡名的②的效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(84539520,0))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,84539520)
	e2:SetTarget(c84539520.thtg)
	e2:SetOperation(c84539520.thop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- ③：这张卡的攻击宣言时，把这张卡以外的自己的手卡·场上1张卡送去墓地才能发动。从卡组把「亚马逊王女」以外的1只「亚马逊」怪兽守备表示特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(84539520,1))
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetCode(EVENT_ATTACK_ANNOUNCE)
	e4:SetCost(c84539520.spcost)
	e4:SetTarget(c84539520.sptg)
	e4:SetOperation(c84539520.spop)
	c:RegisterEffect(e4)
end
-- 过滤函数：筛选属于「亚马逊」(0x4)字段、属于魔法或陷阱卡且能加入手卡的卡。
function c84539520.filter(c)
	return c:IsSetCard(0x4) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- ②效果的发动检查与信息登记函数：确认卡组存在符合条件的「亚马逊」魔陷并登记检索加入手卡的操作信息。
function c84539520.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认自己卡组是否存在至少1张满足 filter 条件的「亚马逊」魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c84539520.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记本连锁的操作信息：将从自己卡组把1张卡加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：提示玩家从卡组选择1张「亚马逊」魔法·陷阱卡加入手卡并给对方确认。
function c84539520.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家发送提示信息，要求选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动玩家从自己卡组选择1张满足 filter 条件的「亚马逊」魔法·陷阱卡。
	local g=Duel.SelectMatchingCard(tp,c84539520.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的「亚马逊」魔法·陷阱卡以效果原因加入发动玩家的手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡向对方玩家确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 代价过滤函数：筛选可以作为代价送去墓地的卡，且当前自己怪兽区已有空位（ft>0）或者该卡本身位于自己主要怪兽区（sequence<5）从而送墓后能腾出格子。
function c84539520.costfilter(c,ft)
	return c:IsAbleToGraveAsCost() and (ft>0 or (c:IsLocation(LOCATION_MZONE) and c:GetSequence()<5))
end
-- ③效果的代价函数：确认除这张卡以外存在可作为代价送墓的自己手卡·场上的卡，根据怪兽区空位决定可选范围并选1张送去墓地。
function c84539520.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 获取发动玩家当前怪兽区的可用空格数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 发动合法性检查：确认自己手卡·场上是否存在至少1张除这张卡 c 以外满足 costfilter 条件的卡可作为代价送去墓地。
	if chk==0 then return Duel.IsExistingMatchingCard(c84539520.costfilter,tp,LOCATION_ONFIELD+LOCATION_HAND,0,1,c,ft) end
	local g=nil
	-- 向发动玩家发送提示信息，要求选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	if ft<=0 then
		-- 当自己怪兽区无空位（ft<=0）时，仅允许从自己怪兽区选择1张除自身以外的卡送墓以腾出怪兽格。
		g=Duel.SelectMatchingCard(tp,c84539520.costfilter,tp,LOCATION_MZONE,0,1,1,c,ft)
	else
		-- 当自己怪兽区有空位（ft>0）时，允许从自己的手卡或场上选择1张除自身以外的卡送墓。
		g=Duel.SelectMatchingCard(tp,c84539520.costfilter,tp,LOCATION_ONFIELD+LOCATION_HAND,0,1,1,c,ft)
	end
	-- 将选中的代价卡以代价原因（REASON_COST）送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- 过滤函数：筛选卡组中属于「亚马逊」(0x4)字段、卡名不是「亚马逊王女」(84539520)且可被特殊召唤的怪兽。【脚本缺陷/YGO311】：IsCanBeSpecialSummoned 省略了第6参数 sumpos（默认 POS_FACEUP），而 spop 仅以守备表示特殊召唤（POS_FACEUP_DEFENSE），存在封锁守备表示特殊召唤或无法守备表示的怪兽时可能误判，应显式传入 POS_FACEUP_DEFENSE。
function c84539520.spfilter(c,e,tp)
	-- 检查该怪兽是否为「亚马逊」字段、卡名不为自身且能被此效果特殊召唤。【脚本缺陷/YGO311】：省略了 IsCanBeSpecialSummoned 的第6参数 sumpos（默认 POS_FACEUP，包含攻击表示），但关联的 spop 仅以守备表示（POS_FACEUP_DEFENSE）特殊召唤；在禁止守备表示特殊召唤的封锁效果或连接怪兽等情况下会误判为可特召，正确写法应改为 c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)。
	return c:IsSetCard(0x4) and not c:IsCode(84539520) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的发动检查与信息登记函数：检查场地格子及卡组是否存在符合条件的「亚马逊」怪兽并登记特召信息。
function c84539520.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：判断自己怪兽区可用空格数是否大于-1（因代价可能腾出1格，配合 costfilter 确保支付代价后至少有1格）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 同时确认自己卡组中是否存在至少1只满足 spfilter 条件的「亚马逊」怪兽可供特殊召唤。
		and Duel.IsExistingMatchingCard(c84539520.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记本连锁的操作信息：将从自己卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ③效果的处理函数：确认怪兽区有空位后，从卡组选择1只「亚马逊王女」以外的「亚马逊」怪兽守备表示特殊召唤。
function c84539520.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理前再次确认自己怪兽区仍有空位，否则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向发动玩家发送提示信息，要求选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家从自己卡组选择1只满足 spfilter 条件的「亚马逊」怪兽。
	local g=Duel.SelectMatchingCard(tp,c84539520.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧守备表示（POS_FACEUP_DEFENSE）特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
