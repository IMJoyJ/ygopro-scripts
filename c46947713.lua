--トランスコード・トーカー
-- 效果：
-- 效果怪兽2只以上
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡是互相连接状态的场合，这张卡以及这张卡所互相连接区的怪兽的攻击力上升500，对方不能把那些作为效果的对象。
-- ②：以除「转码语者」外的自己墓地1只连接3以下的电子界族连接怪兽为对象才能发动（这个效果发动的回合，自己不是电子界族怪兽不能特殊召唤）。那只怪兽在作为这张卡所连接区的自己场上特殊召唤。
function c46947713.initial_effect(c)
	c:EnableReviveLimit()
	-- 效果怪兽2只以上（注册连接召唤手续：至少2只效果怪兽作为连接素材）
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2)
	-- ①：这张卡是互相连接状态的场合，这张卡以及这张卡所互相连接区的怪兽的攻击力上升500，
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetCondition(c46947713.atkcon)
	e1:SetTarget(c46947713.atktg)
	e1:SetValue(500)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	-- 【真缺陷-YGO317】设置e2为不能成为效果对象的抗性效果，但克隆自e1且未设置EFFECT_FLAG_IGNORE_IMMUNE；在ocgcore中card::filter_effect会过滤掉受免疫影响的效果，导致全抗怪兽（不受其他卡效果影响的怪兽）在互相连接状态下无法正确适用该取对象抗性，建议为e2补充e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	-- 设置对象抗性的值函数aux.tgoval：对方不能将这些怪兽作为效果的对象（仅自己可取对象）
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)
	-- ②：以除「转码语者」外的自己墓地1只连接3以下的电子界族连接怪兽为对象才能发动（这个效果发动的回合，自己不是电子界族怪兽不能特殊召唤）。那只怪兽在作为这张卡所连接区的自己场上特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(46947713,0))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,46947713)
	e3:SetCost(c46947713.spcost)
	e3:SetTarget(c46947713.sptg)
	e3:SetOperation(c46947713.spop)
	c:RegisterEffect(e3)
	-- 注册特殊召唤类型的自定义活动计数器（代号46947713），配合counterfilter记录本回合是否特召过非电子界族怪兽
	Duel.AddCustomActivityCounter(46947713,ACTIVITY_SPSUMMON,c46947713.counterfilter)
end
-- 自定义活动计数器过滤函数：返回怪兽是否为电子界族且表侧表示（正确防止里侧特召漏计）
function c46947713.counterfilter(c)
	return c:IsRace(RACE_CYBERSE) and c:IsFaceup()
end
-- ②效果代价函数：检查本回合是否未特召过非电子界族怪兽，并注册本回合只能特召电子界族怪兽的誓约限制
function c46947713.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查本回合非电子界族特殊召唤计数器是否为0
	if chk==0 then return Duel.GetCustomActivityCount(46947713,tp,ACTIVITY_SPSUMMON)==0 end
	-- （这个效果发动的回合，自己不是电子界族怪兽不能特殊召唤。）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c46947713.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向己方玩家tp注册e1（本回合不能特殊召唤非电子界族怪兽的誓约效果）
	Duel.RegisterEffect(e1,tp)
end
-- 誓约限制目标过滤函数：返回非电子界族怪兽（true表示禁止特殊召唤）
function c46947713.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsRace(RACE_CYBERSE)
end
-- ①效果适用条件函数：检查本卡是否处于互相连接状态（互相连接怪兽数>0）
function c46947713.atkcon(e)
	return e:GetHandler():GetMutualLinkedGroupCount()>0
end
-- ①效果适用对象过滤函数：返回是否为本卡自身或与本卡互相连接的怪兽
function c46947713.atktg(e,c)
	local g=e:GetHandler():GetMutualLinkedGroup()
	return c==e:GetHandler() or g:IsContains(c)
end
-- ②效果墓地对象过滤函数：检查是否为除「转码语者」外的连接3以下电子界族连接怪兽，且能在连接区被表侧特殊召唤
function c46947713.filter(c,e,tp,zone)
	return c:IsRace(RACE_CYBERSE) and c:IsLinkBelow(3) and c:IsType(TYPE_LINK) and not c:IsCode(46947713)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
end
-- ②效果取对象函数：计算本卡主要怪兽区连接区掩码zone，并验证或选择自己墓地1只符合条件的连接怪兽
function c46947713.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local zone=bit.band(e:GetHandler():GetLinkedZone(tp),0x1f)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c46947713.filter(chkc,e,tp,zone) end
	-- 发动前检查己方主要怪兽区是否存在可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并检查己方墓地是否存在至少1只可在连接区zone特召的合法目标怪兽
		and Duel.IsExistingTarget(c46947713.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp,zone) end
	-- 向玩家tp发送选择要特殊召唤的卡的提示信息（"请选择要特殊召唤的卡"）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从自己墓地选择1只符合c46947713.filter的连接怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c46947713.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,zone)
	-- 设置当前连锁的特殊召唤操作信息（对象卡g，数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果处理函数：重新计算本卡当前连接区zone，若对象仍与效果关联且连接区非0，则将其表侧特殊召唤至连接区
function c46947713.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的墓地对象怪兽tc
	local tc=Duel.GetFirstTarget()
	local zone=bit.band(e:GetHandler():GetLinkedZone(tp),0x1f)
	if tc:IsRelateToEffect(e) and zone~=0 then
		-- 以效果方式将tc表侧表示特殊召唤到自己主要怪兽区中本卡所连接区zone内
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP,zone)
	end
end
