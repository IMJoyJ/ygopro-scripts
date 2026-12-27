--Witness of the Ancient
-- 效果：
-- 自己场上或墓地有同调怪兽存在的场合：可以把这张卡从手卡特殊召唤。
-- 这张卡特殊召唤的场合：可以从自己的额外卡组·墓地把最多3只卡名不同的同调怪兽当作永续魔法卡使用在自己的魔法与陷阱区域以表侧表示放置，在自己场上把持有放置数量相同等级的1只「弧光衍生物」（机械族·光·攻/守0）特殊召唤，这个效果的发动后，直到回合结束时自己不是同调怪兽不能从额外卡组特殊召唤。
-- 「远古者的见证人」的每个效果1回合各能使用1次。
local s,id,o=GetID()
-- 初始化卡片效果：注册手卡特召的起动效果e1（1回合1次）与特殊召唤成功时放置同调怪兽并特召衍生物的诱发选发效果e2（1回合1次）
function s.initial_effect(c)
	-- 「远古者的见证人」的每个效果1回合各能使用1次。自己场上或墓地有同调怪兽存在的场合：可以把这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 「远古者的见证人」的每个效果1回合各能使用1次。这张卡特殊召唤的场合：可以从自己的额外卡组·墓地把最多3只卡名不同的同调怪兽当作永续魔法卡使用在自己的魔法与陷阱区域以表侧表示放置，在自己场上把持有放置数量相同等级的1只「弧光衍生物」（机械族·光·攻/守0）特殊召唤，这个效果的发动后，直到回合结束时自己不是同调怪兽不能从额外卡组特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"放置怪兽"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
-- 定义筛选条件：表侧表示的同调怪兽
function s.cfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SYNCHRO)
end
-- 效果①的condition函数：检查自己场上或墓地是否存在表侧表示的同调怪兽
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定自己怪兽区或墓地是否存在至少1只符合cfilter的卡
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil)
end
-- 效果①的target函数：检查自己怪兽区是否有空位且此卡可被特殊召唤
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁的CATEGORY_SPECIAL_SUMMON操作信息，对象为自身、数量为1
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果①的operation函数：若此卡仍与当前连锁相关联，则将其表侧表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将此卡表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义放置筛选条件：同调怪兽、未被禁止且满足自己魔法与陷阱区域的唯一性检查
function s.placefilter(c,tp)
	return c:IsType(TYPE_SYNCHRO) and not c:IsForbidden()
		and c:CheckUniqueOnField(tp,LOCATION_SZONE)
end
-- 效果②的target函数：计算可放置卡名不同的同调怪兽最大数量(不超过魔陷区空位及3)，并检查是否存在某个数量i可特殊召唤对应等级的「弧光衍生物」
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	local res=false
	-- 获取自己额外卡组与墓地中符合placefilter条件的全部卡组
	local g=Duel.GetMatchingGroup(s.placefilter,tp,LOCATION_EXTRA+LOCATION_GRAVE,0,nil,tp)
	local ct=g:GetClassCount(Card.GetCode)
	-- 将最大可选数量ct限制为不超过自己魔法与陷阱区的可用空位数
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<ct then ct=Duel.GetLocationCount(tp,LOCATION_SZONE) end
	if ct>3 then ct=3 end
	for i=1,ct do
		-- 检查玩家是否能特殊召唤等级为i的机械族·光属性·攻/守0的「弧光衍生物」
		if Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,0,0,i,RACE_MACHINE,ATTRIBUTE_LIGHT) then
			res=true
			break
		end
	end
	-- 发动条件检查：确认自己魔法与陷阱区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动条件检查：确认自己怪兽区至少有1个空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and res end
	-- 设置当前连锁的CATEGORY_TOKEN操作信息，数量为1
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 设置当前连锁的CATEGORY_SPECIAL_SUMMON操作信息，数量为1
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- SubGroup检查函数：所选卡片卡名各不相同，且能特殊召唤等级等于所选数量的「弧光衍生物」
function s.gcheck(g,tp)
	-- 检查卡片组g是否卡名互不相同且当前可特召等级为g数量的光属性机械族衍生物
	return aux.dncheck(g) and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,0,0,g:GetCount(),RACE_MACHINE,ATTRIBUTE_LIGHT)
end
-- 效果②的operation函数：从自己额外卡组·墓地选最多3只卡名不同的同调怪兽当作永续魔法卡表侧放置到自己魔陷区，并在自己场上特殊召唤等级等于放置数量的1只「弧光衍生物」（存在sg未判空缺陷）
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己魔法与陷阱区是否仍有空位
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 获取自己魔法与陷阱区的可用空位数ft
		local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
		if ft>3 then ft=3 end
		-- 获取自己额外卡组与墓地中受王家长眠之谷过滤后仍可放置的同调怪兽组
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.placefilter),tp,LOCATION_EXTRA+LOCATION_GRAVE,0,nil,tp)
		if g:GetCount()>0 then
			-- 向自己玩家提示选择要放置到场上的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
			local sg=g:SelectSubGroup(tp,s.gcheck,false,1,ft,tp)
			-- 遍历选中的卡片组sg（注：前一行SelectSubGroup在无匹配子集时会返回nil，此处与后续sg:GetCount()均缺判空）
			for tc in aux.Next(sg) do
				-- 将选中的同调怪兽表侧表示放置到自己的魔法与陷阱区域
				Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
				-- 当作永续魔法卡使用在自己的魔法与陷阱区域以表侧表示放置
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetCode(EFFECT_CHANGE_TYPE)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
				e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
				tc:RegisterEffect(e1)
			end
			-- 【真实脚本缺陷/YGO308】SelectSubGroup返回值sg未判空（分析器指向此处，实际危险点在第79行aux.Next(sg)与第90行sg:GetCount()）。第76行仅检查g:GetCount()>0而未先用g:CheckSubGroup(s.gcheck,1,ft,tp)校验，若效果处理时场上状况变化导致没有任何子集满足s.gcheck（例如无法特召任何对应等级的衍生物或受王谷影响），即使cancelable=false，SelectSubGroup仍会返回nil，导致报错崩溃。应在SelectSubGroup前加CheckSubGroup检查并对sg判空。
			if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
				-- 判断自己是否仍能特殊召唤等级等于sg:GetCount()的「弧光衍生物」（因sg未判空有nil报错风险）
				and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,0,0,sg:GetCount(),RACE_MACHINE,ATTRIBUTE_LIGHT) then
				-- 创建「弧光衍生物」(id+o)
				local token=Duel.CreateToken(tp,id+o)
				-- 在自己场上把持有放置数量相同等级的1只「弧光衍生物」（机械族·光·攻/守0）特殊召唤
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_CHANGE_LEVEL)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
				e1:SetValue(sg:GetCount())
				token:RegisterEffect(e1,true)
				-- 将创建并调整等级后的「弧光衍生物」表侧表示特殊召唤到自己场上
				Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
	-- 这个效果的发动后，直到回合结束时自己不是同调怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将额外卡组特殊召唤限制效果e1注册给玩家tp（直到回合结束时）
	Duel.RegisterEffect(e1,tp)
end
-- 特召限制判定函数：禁止从额外卡组特殊召唤同调怪兽以外的怪兽
function s.splimit(e,c)
	return not c:IsType(TYPE_SYNCHRO) and c:IsLocation(LOCATION_EXTRA)
end
