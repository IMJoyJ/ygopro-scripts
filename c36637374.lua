--烙印開幕
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：选自己1张手卡丢弃。那之后，从卡组选1只「死狱乡」怪兽加入手卡或守备表示特殊召唤。这张卡的发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤。
-- ②：自己场上的融合怪兽被效果破坏的场合，可以作为代替把墓地的这张卡除外。
function c36637374.initial_effect(c)
	-- ①：选自己1张手卡丢弃。那之后，从卡组选1只「死狱乡」怪兽加入手卡或守备表示特殊召唤。这张卡的发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON+CATEGORY_HANDES_SELF)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,36637374)
	e1:SetTarget(c36637374.target)
	e1:SetOperation(c36637374.activate)
	c:RegisterEffect(e1)
	-- ②：自己场上的融合怪兽被效果破坏的场合，可以作为代替把墓地的这张卡除外。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,36637375)
	e2:SetTarget(c36637374.reptg)
	e2:SetValue(c36637374.repval)
	e2:SetOperation(c36637374.repop)
	c:RegisterEffect(e2)
end
-- 过滤条件：卡名含「死狱乡」(0x164)的怪兽，且可加入手卡或在有空位(check)时可守备表示特殊召唤
function c36637374.selfilter(c,e,tp,check)
	return c:IsSetCard(0x164) and c:IsType(TYPE_MONSTER)
		and (c:IsAbleToHand() or check and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE))
end
-- ①效果的目标函数：校验自己有可丢弃的其他手卡且卡组中存在满足selfilter的怪兽，并设置丢弃手卡的操作信息
function c36637374.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位（用于后续判断能否守备表示特殊召唤）
	local check=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	-- 发动前校验（chk==0）之一：自己手卡中（排除正发动的这张卡）是否至少有1张可被丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler())
		-- 发动前校验（chk==0）之二：自己卡组是否存在至少1只满足selfilter的「死狱乡」怪兽
		and Duel.IsExistingMatchingCard(c36637374.selfilter,tp,LOCATION_DECK,0,1,nil,e,tp,check) end
	-- 设置操作信息：预计丢弃自己1张手卡
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
end
-- ①效果的处理函数：若作为魔法卡发动则施加本回合额外卡组只能特召融合怪兽的限制；丢弃1张手卡后从卡组选1只「死狱乡」怪兽加入手卡或守备表示特殊召唤
function c36637374.activate(e,tp,eg,ep,ev,re,r,rp)
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 这张卡的发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤。那之后，选自己1张手卡丢弃并从卡组选1只「死狱乡」怪兽加入手卡或守备表示特殊召唤（含②效果代破逻辑）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetTargetRange(1,0)
		e1:SetTarget(c36637374.splimit)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 向玩家tp注册本回合剩余时间内的自肃效果：不能从额外卡组特殊召唤融合怪兽以外的怪兽
		Duel.RegisterEffect(e1,tp)
	end
	-- 让玩家tp选择1张手卡作为效果丢弃（REASON_EFFECT+REASON_DISCARD），若成功丢弃则继续后续处理
	if Duel.DiscardHand(tp,nil,1,1,REASON_EFFECT+REASON_DISCARD)~=0 then
		-- 中断当前效果（此后的检索/特殊召唤与丢弃手卡不同时处理）
		Duel.BreakEffect()
		-- 重新检查自己怪兽区是否至少有1个空位（丢弃后可能影响状态）
		local check=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 向发动玩家tp发送提示消息：请选择要操作的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
		-- 让玩家tp从自己卡组选择1只满足selfilter的「死狱乡」怪兽
		local g=Duel.SelectMatchingCard(tp,c36637374.selfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,check)
		if #g==0 then return end
		local tc=g:GetFirst()
		-- 【真实脚本缺陷·YGO311】本效果后续仅以守备表示特殊召唤（POS_FACEUP_DEFENSE），且上方selfilter已正确传递POS_FACEUP_DEFENSE，但此处tc:IsCanBeSpecialSummoned省略了第6参数sumpos（默认POS_FACEUP，包含攻击表示）；在表示形式封锁或连接怪兽等场合下可能误判为可守备特召，进而错误弹出选项或进入无效特召分支。应改为 tc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
		if check and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
			-- 若该怪兽无法加入手卡，或玩家在“加入手卡(1190)/特殊召唤(1152)”选项中选择了特殊召唤，则执行特召分支
			and (not tc:IsAbleToHand() or Duel.SelectOption(tp,1190,1152)==1) then
			-- 将选中的「死狱乡」怪兽以表侧守备表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		else
			-- 将选中的「死狱乡」怪兽加入自己手卡
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			-- 向对方玩家（1-tp）展示刚加入手卡的怪兽
			Duel.ConfirmCards(1-tp,tc)
		end
	end
end
-- 自肃过滤条件：来自额外卡组（LOCATION_EXTRA）且不是融合怪兽（TYPE_FUSION）的卡
function c36637374.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_FUSION)
end
-- 代破过滤条件：自己怪兽区表侧表示、融合怪兽、因效果即将被破坏且尚未被其他效果代替破坏的卡
function c36637374.repfilter(c,tp)
	return c:IsFaceup() and c:IsType(TYPE_FUSION) and c:IsLocation(LOCATION_MZONE)
		and c:IsControler(tp) and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
-- ②效果的代替破坏目标函数：检查墓地的自身可被除外且存在符合repfilter的怪兽，并询问玩家是否适用代替破坏
function c36637374.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(c36637374.repfilter,1,nil,tp) end
	-- 弹出询问窗口，让玩家tp选择是否适用墓地这张卡的代替破坏效果
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
-- 代替破坏判定函数：判断卡片c是否符合自己场上表侧表示融合怪兽因效果破坏的条件
function c36637374.repval(e,c)
	return c36637374.repfilter(c,e:GetHandlerPlayer())
end
-- ②效果的代替破坏处理函数：将墓地的这张卡表侧除外作为破坏代替
function c36637374.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 将墓地的这张卡以效果（REASON_EFFECT）表侧除外
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
end
