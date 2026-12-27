--ヴァリアンツB－バロン
-- 效果：
-- ←1 【灵摆】 1→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：自己主要阶段才能发动。这张卡在正对面的自己的主要怪兽区域特殊召唤。这个效果的发动后，直到回合结束时自己不是「群豪」怪兽不能特殊召唤（除从额外卡组的特殊召唤外）。
-- 【怪兽效果】
-- 这个卡名的①②的怪兽效果1回合各能使用1次。
-- ①：这张卡是已特殊召唤的场合，以这张卡以外的自己的主要怪兽区域1只「群豪」怪兽为对象才能发动。那只自己怪兽的位置向那个相邻的怪兽区域移动。
-- ②：怪兽区域的这张卡向其他的怪兽区域移动的场合，以自己或者对方的灵摆区域1张卡为对象才能发动。那张卡在那个相邻的魔法与陷阱区域当作永续魔法卡使用以表侧表示放置。
function c14418464.initial_effect(c)
	-- 为这张灵摆怪兽卡注册灵摆召唤及作为灵摆卡在灵摆区域发动的通用属性
	aux.EnablePendulumAttribute(c)
	-- ①：自己主要阶段才能发动。这张卡在正对面的自己的主要怪兽区域特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,14418464)
	e1:SetTarget(c14418464.sptg)
	e1:SetOperation(c14418464.spop)
	c:RegisterEffect(e1)
	-- ①：这张卡是已特殊召唤的场合，以这张卡以外的自己的主要怪兽区域1只「群豪」怪兽为对象才能发动。那只自己怪兽的位置向那个相邻的怪兽区域移动。【缺陷提示：seqtg第75行if chkc漏写chkc~=e:GetHandler()】
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,14418465)
	e2:SetCondition(c14418464.seqcon)
	e2:SetTarget(c14418464.seqtg)
	e2:SetOperation(c14418464.seqop)
	c:RegisterEffect(e2)
	-- ②：怪兽区域的这张卡向其他的怪兽区域移动的场合，以自己或者对方的灵摆区域1张卡为对象才能发动。那张卡在那个相邻的魔法与陷阱区域当作永续魔法卡使用以表侧表示放置。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_MOVE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,14418466)
	e3:SetCondition(c14418464.mvcon)
	e3:SetTarget(c14418464.mvtg)
	e3:SetOperation(c14418464.mvop)
	c:RegisterEffect(e3)
end
-- 灵摆①效果的发动校验：计算本卡所在灵摆区正对面的主要怪兽区域位掩码zone，确认本卡能特召到该格子并登记特召操作信息
function c14418464.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local zone=1<<c:GetSequence()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone) end
	-- 设置当前连锁的操作信息：预计将本卡自身（1张）特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 灵摆①效果的处理函数：若本卡仍与效果联系则特殊召唤到正对面的主要怪兽区域，并在发动玩家场上施加直到回合结束的特殊召唤自肃
function c14418464.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local zone=1<<c:GetSequence()
	if c:IsRelateToEffect(e) then
		-- 将本卡以表侧表示特殊召唤到自己主要怪兽区域中正对面的zone格子
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP,zone)
	end
	-- 这个效果的发动后，直到回合结束时自己不是「群豪」怪兽不能特殊召唤（除从额外卡组的特殊召唤外）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c14418464.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将特殊召唤限制效果注册到发动玩家tp上，持续至回合结束
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤自肃过滤函数：禁止特殊召唤既非「群豪」(0x17d)字段又不在额外卡组的怪兽
function c14418464.splimit(e,c)
	return not c:IsSetCard(0x17d) and not c:IsLocation(LOCATION_EXTRA)
end
-- 怪兽①效果的发动条件：确认本卡是通过特殊召唤方式出场的
function c14418464.seqcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SPECIAL)
end
-- 怪兽①效果的对象过滤函数：检查位于主要怪兽区域(seq<=4)的表侧「群豪」怪兽，且其左右相邻至少有一个空闲主要怪兽格
function c14418464.filter(c)
	local seq=c:GetSequence()
	local tp=c:GetControler()
	if seq>4 or not c:IsSetCard(0x17d) or c:IsFacedown() then return false end
	-- 检查对象怪兽左侧相邻主要怪兽格子(seq-1)是否为空且可用
	return (seq>0 and Duel.CheckLocation(tp,LOCATION_MZONE,seq-1))
		-- 或检查对象怪兽右侧相邻主要怪兽格子(seq+1)是否为空且可用
		or (seq<4 and Duel.CheckLocation(tp,LOCATION_MZONE,seq+1))
end
-- 怪兽①效果的目标校验与选择：选择本卡以外的自己主要怪兽区域1只可移动的「群豪」怪兽为对象（第75行if chkc存在YGO304漏排除自身缺陷）
function c14418464.seqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验分支漏写了chkc~=e:GetHandler()：卡文要求「以这张卡以外的自己的主要怪兽区域1只「群豪」怪兽为对象」，且同函数第76行IsExistingTarget与第78行SelectTarget均已排除e:GetHandler()，此处未排除会导致「暗迁士」等转移效果对象的卡片能合法将对象改选为本卡自身，应在条件中补上chkc~=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c14418464.filter(chkc) end
	-- 发动条件检查：确认自己主要怪兽区域存在除本卡自身以外、符合移动条件的至少1只「群豪」怪兽
	if chk==0 then return Duel.IsExistingTarget(c14418464.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向发动玩家发送提示信息：请选择移动位置的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(14418464,0))  --"请选择移动位置的怪兽"
	-- 让发动玩家从自己主要怪兽区域选择1只除本卡以外、符合条件的「群豪」怪兽作为效果对象
	Duel.SelectTarget(tp,c14418464.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- 怪兽①效果的处理函数：校验对象怪兽仍在主要怪兽区域且存在可用的相邻空格，让玩家选择目标格子后将对象怪兽移动过去
function c14418464.seqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果发动时选取的对象怪兽
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local seq=tc:GetSequence()
	if seq>4 then return end
	local flag=0
	-- 若对象怪兽左侧相邻格子(seq-1)为空且可用，则将该格子加入可选掩码flag
	if seq>0 and Duel.CheckLocation(tp,LOCATION_MZONE,seq-1) then flag=flag|(1<<(seq-1)) end
	-- 若对象怪兽右侧相邻格子(seq+1)为空且可用，则将该格子加入可选掩码flag
	if seq<4 and Duel.CheckLocation(tp,LOCATION_MZONE,seq+1) then flag=flag|(1<<(seq+1)) end
	if flag==0 then return end
	-- 向发动玩家发送提示信息：请选择要移动到的位置
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)  --"请选择要移动到的位置"
	-- 让发动玩家在自己主要怪兽区域中从可选相邻空格flag内选择1个目标格子
	local s=Duel.SelectField(tp,1,LOCATION_MZONE,0,~flag)
	local nseq=math.log(s,2)
	-- 将对象怪兽移动到玩家选中的相邻主要怪兽区域序号nseq
	Duel.MoveSequence(tc,nseq)
end
-- 怪兽②效果的发动条件：确认本卡移动前与移动后都在怪兽区域，且格子序号发生变化或控制者发生变化
function c14418464.mvcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsLocation(LOCATION_MZONE)
		and (c:GetPreviousSequence()~=c:GetSequence() or c:GetPreviousControler()~=tp)
end
-- 怪兽②效果的对象过滤函数：检查灵摆区域的卡（序号0或4）其相邻的魔陷区格子（序号1或3）是否空闲可用
function c14418464.mvfilter(c)
	local seq=c:GetSequence()
	local tp=c:GetControler()
	-- 检查左侧灵摆区(seq==0)相邻的魔陷区(seq==1)是否为空且可用
	return (seq==0 and Duel.CheckLocation(tp,LOCATION_SZONE,1))
		-- 或检查右侧灵摆区(seq==4)相邻的魔陷区(seq==3)是否为空且可用
		or (seq==4 and Duel.CheckLocation(tp,LOCATION_SZONE,3))
end
-- 怪兽②效果的目标校验与选择：校验并选择自己或对方灵摆区域1张可移动到相邻魔陷区的卡作为对象
function c14418464.mvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_PZONE) and c14418464.mvfilter(chkc) end
	-- 发动条件检查：确认双方灵摆区域存在至少1张相邻魔陷区有空位的卡
	if chk==0 then return Duel.IsExistingTarget(c14418464.mvfilter,tp,LOCATION_PZONE,LOCATION_PZONE,1,nil) end
	-- 向发动玩家发送提示信息：请选择移动位置的卡
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(14418464,1))  --"请选择移动位置的卡"
	-- 让发动玩家从自己或对方的灵摆区域选择1张符合条件的卡作为对象
	Duel.SelectTarget(tp,c14418464.mvfilter,tp,LOCATION_PZONE,LOCATION_PZONE,1,1,nil)
end
-- 怪兽②效果的处理函数：将对象灵摆卡移动到其控制者场上对应的相邻魔陷区，并赋予其永续魔法卡的类型改变效果
function c14418464.mvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果发动时选取的对象灵摆卡
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local seq=tc:GetSequence()
	if seq~=0 and seq~=4 then return end
	local nseq=0
	if seq==0 then nseq=1 end
	if seq==4 then nseq=3 end
	-- 将对象灵摆卡表侧表示移动到其控制者场上对应的相邻魔法与陷阱区域(1<<nseq)
	if Duel.MoveToField(tc,tp,tc:GetControler(),LOCATION_SZONE,POS_FACEUP,true,1<<nseq) then
		-- 当作永续魔法卡使用以表侧表示放置。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		tc:RegisterEffect(e1)
	end
end
