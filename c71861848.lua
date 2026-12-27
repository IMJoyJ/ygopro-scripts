--転生炎獣コヨーテ
-- 效果：
-- 这个卡名的效果1回合只能使用1次。
-- ①：这张卡作为连接素材送去墓地的回合的结束阶段可以从以下效果选择1个发动。
-- ●以「转生炎兽 郊狼」以外的自己墓地1只「转生炎兽」怪兽为对象才能发动。那只怪兽守备表示特殊召唤。
-- ●以「转生炎兽 郊狼」以外的自己墓地1张「转生炎兽」卡为对象才能发动。那张卡加入手卡。
function c71861848.initial_effect(c)
	-- 记录「这张卡作为连接素材送去墓地的回合」的状态（送墓事件时若原因为连接召唤则登记标识）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EVENT_BE_MATERIAL)
	e1:SetOperation(c71861848.regop)
	c:RegisterEffect(e1)
	-- 「这个卡名的效果1回合只能使用1次。①：这张卡作为连接素材送去墓地的回合的结束阶段可以从以下效果选择1个发动。●以「转生炎兽 郊狼」以外的自己墓地1只「转生炎兽」怪兽为对象才能发动。那只怪兽守备表示特殊召唤。」
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(71861848,0))  --"特殊召唤"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,71861848)
	e2:SetCondition(c71861848.condition)
	e2:SetTarget(c71861848.sptg)
	e2:SetOperation(c71861848.spop)
	c:RegisterEffect(e2)
	-- 「●以「转生炎兽 郊狼」以外的自己墓地1张「转生炎兽」卡为对象才能发动。那张卡加入手卡。」（与e2共用同卡名1回合1次限制）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(71861848,1))  --"加入手卡"
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,71861848)
	e3:SetCondition(c71861848.condition)
	e3:SetTarget(c71861848.thtg)
	e3:SetOperation(c71861848.thop)
	c:RegisterEffect(e3)
end
-- 素材送墓事件处理函数：若本卡是作为连接素材（r==REASON_LINK）送去墓地，则登记持续到回合结束的标识
function c71861848.regop(e,tp,eg,ep,ev,re,r,rp)
	if r==REASON_LINK then
		e:GetHandler():RegisterFlagEffect(71861848,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
-- 结束阶段发动条件函数：检查本卡是否带有连接素材送墓的标识（FlagEffect>0）
function c71861848.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(71861848)>0
end
-- 特召过滤函数：筛选「转生炎兽 郊狼」（71861848）以外、可表侧守备表示特召的「转生炎兽」怪兽
function c71861848.spfilter(c,e,tp)
	return c:IsSetCard(0x119) and not c:IsCode(71861848) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ●特殊召唤分支取对象及对象转移校验函数：检查空位与墓地对象并选择1只怪兽
function c71861848.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【静态诊断 YGO304 / 防御性不一致（Info）】对象转移校验 if chkc then 缺少单侧控制者限定 chkc:IsControler(tp)，与同函数单侧 Duel.IsExistingTarget/Duel.SelectTarget(tp,LOCATION_GRAVE,0,...) 不一致。当前 OCG 暂无非场上转对象卡，属防御性修正，严格按规范应补上 chkc:IsControler(tp)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c71861848.spfilter(chkc,e,tp) end
	-- 发动条件检查：确认自己怪兽区域有至少1个可用格子
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检查：确认自己墓地至少有1只满足 c71861848.spfilter 的怪兽可作为对象
		and Duel.IsExistingTarget(c71861848.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只满足条件的「转生炎兽」怪兽并设为效果对象
	local g=Duel.SelectTarget(tp,c71861848.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的特殊召唤操作信息（对象为所选怪兽 g，数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ●特殊召唤分支处理函数：若对象仍关联且自己怪兽区有空位，将其表侧守备表示特殊召唤
function c71861848.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽 tc
	local tc=Duel.GetFirstTarget()
	-- 检查对象怪兽仍与效果关联且自己怪兽区域仍有空位
	if tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 将对象怪兽以表侧守备表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
-- 回收过滤函数：筛选「转生炎兽 郊狼」（71861848）以外且可加入手卡的「转生炎兽」卡
function c71861848.thfilter(c)
	return c:IsSetCard(0x119) and c:IsAbleToHand() and not c:IsCode(71861848)
end
-- ●加入手卡分支取对象及对象转移校验函数：检查墓地对象并选择1张卡加入手卡
function c71861848.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【静态诊断 YGO304 / 防御性不一致（Info）】对象转移校验 if chkc then 缺少单侧控制者限定 chkc:IsControler(tp)，与同函数单侧 Duel.IsExistingTarget/Duel.SelectTarget(tp,LOCATION_GRAVE,0,...) 不一致。当前 OCG 暂无非场上转对象卡，属防御性修正，严格按规范应补上 chkc:IsControler(tp)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c71861848.thfilter(chkc) end
	-- 发动条件检查：确认自己墓地至少有1张满足 c71861848.thfilter 的卡可作为对象（注：传入的多余参数 e,tp 会被忽略）
	if chk==0 then return Duel.IsExistingTarget(c71861848.thfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 提示玩家选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1张满足条件的「转生炎兽」卡并设为效果对象
	local g=Duel.SelectTarget(tp,c71861848.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置当前连锁的加入手卡操作信息（对象为所选卡 g，数量1）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ●加入手卡分支处理函数：若对象仍与效果关联，将其加入持有者手卡
function c71861848.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡 tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象卡以效果原因加入持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
